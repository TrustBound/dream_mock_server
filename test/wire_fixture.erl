%% HTTP/1.1 probe for tests which need unmodified bytes, individual chunks,
%% invalid requests or an intentionally missing Host header.
-module(wire_fixture).
-export([send_request/4]).

send_request(Port, {request, Method, Path, Query, Headers, Body}, HeadersOnly, Oversized) ->
    try
        {ok, Socket} = gen_tcp:connect({127,0,0,1}, Port,
            [binary, {packet,line}, {active,false}], 5000),
        try
            Request = [verb(Method), " ", Path, query(Query), " HTTP/1.1\r\n",
                       host_header(Headers, Port), "Connection: close\r\n", length_header(Body, Oversized),
                       [[Key, ": ", Value, "\r\n"] || {Key, Value} <- Headers],
                       "\r\n", Body],
            ok = gen_tcp:send(Socket, Request),
            {ok, StatusLine} = line(Socket),
            [_, Code | _] = binary:split(StatusLine, <<" ">>, [global]),
            Fields = headers(Socket, []),
            Payload = read_body(Socket, Fields, HeadersOnly orelse Method =:= head),
            {ok, {response, binary_to_integer(Code), application_headers(Fields), Payload}}
        after
            gen_tcp:close(Socket)
        end
    catch
        Class:Reason:Trace -> {error, iolist_to_binary(io_lib:format("~p: ~p in ~p", [Class, Reason, Trace]))}
    end.

host_header(Headers, Port) ->
    case lists:keymember(<<"host">>, 1, Headers) of
        true -> [];
        false -> ["Host: localhost:", integer_to_binary(Port), "\r\n"]
    end.

verb({other, Name}) -> Name;
verb(Method) -> string:uppercase(atom_to_binary(Method, utf8)).

query(none) -> [];
query({some, Query}) -> ["?", Query].

length_header(_, true) -> "Content-Length: 10000001\r\n";
length_header(Body, false) ->
    ["Content-Length: ", integer_to_binary(byte_size(Body)), "\r\n"].

line(Socket) ->
    ok = inet:setopts(Socket, [{packet,line}]),
    gen_tcp:recv(Socket, 0, 20000).

headers(Socket, Acc) ->
    case line(Socket) of
        {ok, <<"\r\n">>} -> lists:reverse(Acc);
        {ok, Line} ->
            [Name, Value] = binary:split(Line, <<":">>),
            headers(Socket, [{string:lowercase(Name), string:trim(Value)}|Acc])
    end.

application_headers(Fields) ->
    Framing = [<<"content-length">>, <<"connection">>, <<"date">>,
               <<"server">>, <<"transfer-encoding">>],
    [Header || {Key, _} = Header <- Fields, not lists:member(Key, Framing)].

read_body(_, _, true) -> {bytes, <<>>};
read_body(Socket, Fields, false) ->
    case proplists:get_value(<<"transfer-encoding">>, Fields) of
        <<"chunked">> -> chunks(Socket, []);
        undefined ->
            Size = binary_to_integer(proplists:get_value(<<"content-length">>, Fields)),
            {bytes, bytes(Socket, Size)}
    end.

bytes(_, 0) -> <<>>;
bytes(Socket, Size) ->
    ok = inet:setopts(Socket, [{packet,raw}]),
    {ok, Data} = gen_tcp:recv(Socket, Size, 20000),
    Data.

chunks(Socket, Acc) ->
    case line(Socket) of
        {error, closed} -> {dropped, lists:reverse(Acc)};
        {ok, <<"0\r\n">>} ->
            {ok, <<"\r\n">>} = line(Socket),
            {stream, lists:reverse(Acc)};
        {ok, Line} ->
            Chunk = bytes(Socket, binary_to_integer(string:trim(Line), 16)),
            {ok, <<"\r\n">>} = line(Socket),
            chunks(Socket, [Chunk|Acc])
    end.
