///|
#cfg(target="native")
async test "get_json parses response from the configured base URL" {
  @async.with_task_group() <| group => {
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    group.spawn_bg(no_wait=true) <| () => {
      server.run_forever() <| ((request, _body, conn) => {
        assert_eq(request.path, "/repos/example/project")
        conn.send_response(200, "OK", extra_headers={
          "Content-Type": "application/json",
        })
        conn.write("{\"name\":\"project\"}")
      })
    }
    let client = @client.GitHubClient::new(
      "",
      base_url="http://127.0.0.1:\{server.addr.port()}",
    )
    defer client.close()
    let response = client.get_json("/repos/example/project")
    json_inspect(response, content={ "name": "project" })
  }
}
