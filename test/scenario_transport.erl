-module(scenario_transport).
-export([create_identity/1, remove_identity/1, send/3]).

%% Each concurrent scenario owns its files. Nothing is installed in a trust
%% store. A one-day certificate for localhost is the only local trust anchor.
create_identity(Port) ->
    Suffix = binary:encode_hex(crypto:strong_rand_bytes(12)),
    Dir = filename:join(<<"build">>, <<"scenario-", Suffix/binary>>),
    ok = file:make_dir(Dir),
    ok = file:change_mode(Dir, 8#700),
    Cert = filename:join(Dir, <<"cert.pem">>),
    Key = filename:join(Dir, <<"key.pem">>),
    Endpoint = {secure, Port, Cert, Key},
    try
        Common = ["req", "-x509", "-newkey", "ec", "-nodes", "-days", "1",
                  "-pkeyopt", "ec_paramgen_curve:P-256"],
        Authority = filename:join(Dir, <<"ca.pem">>),
        Signer = filename:join(Dir, <<"ca.key">>),
        ok = generate(Common ++ ["-subj", "/CN=Scenario CA",
                                 "-addext", "basicConstraints=critical,CA:TRUE",
                                 "-keyout", Signer, "-out", Authority]),
        ok = generate(Common ++ ["-subj", "/CN=localhost",
                                 "-addext", "subjectAltName=DNS:localhost",
                                 "-addext", "basicConstraints=critical,CA:FALSE",
                                 "-CA", Authority, "-CAkey", Signer,
                                 "-keyout", Key, "-out", Cert]),
        Endpoint
    catch
        Class:Reason:Trace ->
            remove_identity(Endpoint),
            erlang:raise(Class, Reason, Trace)
    end.

generate(Args) ->
    Tool = open_port({spawn_executable, os:find_executable("openssl")},
                     [binary, exit_status, stderr_to_stdout, {args, Args}]),
    await_exit(Tool, <<>>).

await_exit(Tool, Log) ->
    receive
        {Tool, {data, More}} -> await_exit(Tool, <<Log/binary, More/binary>>);
        {Tool, {exit_status, 0}} -> ok;
        {Tool, {exit_status, Code}} -> error({openssl, Code, Log})
    after 5000 ->
        port_close(Tool),
        error(certificate_timeout)
    end.

remove_identity({clear, _Port}) -> nil;
remove_identity({secure, _Port, Cert, Key}) ->
    Dir = filename:dirname(Cert),
    [case file:delete(Path) of ok -> ok; {error, enoent} -> ok end
     || Path <- [Cert, Key, filename:join(Dir, <<"ca.pem">>), filename:join(Dir, <<"ca.key">>)]],
    ok = file:del_dir(filename:dirname(Cert)),
    nil.

send({clear, Port}, Method, Path) ->
    request(Port, Method, Path, http, #{transport => tcp, protocols => [http]});
send({secure, Port, Cert, _Key}, Method, Path) ->
    Tls = [{verify, verify_peer}, {cacertfile, filename:join(binary_to_list(filename:dirname(Cert)), "ca.pem")},
           {server_name_indication, "localhost"}],
    request(Port, Method, Path, http2,
            #{transport => tls, protocols => [http2, http], tls_opts => Tls}).

request(Port, Method, Path, Expected, Options) ->
    {ok, _} = application:ensure_all_started(gun),
    case gun:open("localhost", Port, Options#{retry => 0}) of
        {ok, Pid} ->
            try
                case gun:await_up(Pid, 5000) of
                    {ok, Expected} ->
                        Ref = gun:request(Pid, Method, Path, [], <<>>),
                        response(Pid, Ref, gun:await(Pid, Ref, 20000));
                    Other -> failure({expected_protocol, Expected, received, Other})
                end
            after
                gun:close(Pid)
            end;
        {error, Reason} -> failure({open, Reason})
    end.

response(_, _, {response, fin, Status, Headers}) ->
    {ok, {response, Status, Headers, <<>>}};
response(Pid, Ref, {response, nofin, Status, Headers}) ->
    case gun:await_body(Pid, Ref, 20000) of
        {ok, Bytes} -> {ok, {response, Status, Headers, Bytes}};
        Other -> failure({body, Other})
    end;
response(_, _, Other) -> failure({response, Other}).

failure(Reason) ->
    {error, unicode:characters_to_binary(io_lib:format("~p", [Reason]))}.
