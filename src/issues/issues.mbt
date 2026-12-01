///|
/// An issue.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Issue {
  id : Double
  number : Int32
  title : String
  body : String?
  state : String
  html_url : String
}

///|
pub impl Show for Issue with fn output(self, logger) {
  logger.write_string("{id: ")
  logger.write_string(@debug.to_string(self.id))
  logger.write_string(", number: ")
  logger.write_string(@debug.to_string(self.number))
  logger.write_string(", title: ")
  logger.write_string(@debug.to_string(self.title))
  logger.write_string(", body: ")
  logger.write_string(@debug.to_string(self.body))
  logger.write_string(", state: ")
  logger.write_string(@debug.to_string(self.state))
  logger.write_string(", html_url: ")
  logger.write_string(@debug.to_string(self.html_url))
  logger.write_string("}")
}

///|
/// List issues for a repository.
pub async fn list(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  state? : String,
  per_page? : Int32,
) -> Array[Issue] {
  let s = state.unwrap_or("open")
  let pp = per_page.unwrap_or(30)
  let json = client.get_json(
    "/repos/\{owner}/\{repo}/issues?state=\{s}&per_page=\{pp}",
  )
  @json.from_json(json)
}

///|
/// Get a single issue.
pub async fn get(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
) -> Issue {
  let json = client.get_json("/repos/\{owner}/\{repo}/issues/\{number}")
  @json.from_json(json)
}

///|
/// Create an issue.
pub async fn create(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  title : String,
  body? : String,
) -> Issue {
  let obj : Map[String, Json] = { "title": ToJson::to_json(title) }
  match body {
    Some(b) => obj.set("body", ToJson::to_json(b))
    None => ()
  }
  let json = client.post_json(
    "/repos/\{owner}/\{repo}/issues",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}

///|
/// Update an issue (title, body, state).
pub async fn update(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
  title? : String,
  body? : String,
  state? : String,
) -> Issue {
  let obj : Map[String, Json] = Map([])
  match title {
    Some(t) => obj.set("title", ToJson::to_json(t))
    None => ()
  }
  match body {
    Some(b) => obj.set("body", ToJson::to_json(b))
    None => ()
  }
  match state {
    Some(s) => obj.set("state", ToJson::to_json(s))
    None => ()
  }
  let json = client.patch_json(
    "/repos/\{owner}/\{repo}/issues/\{number}",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}

///|
/// Add labels to an issue.
pub async fn add_labels(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
  labels : Array[String],
) -> Json {
  let obj : Map[String, Json] = { "labels": ToJson::to_json(labels) }
  client.post_json(
    "/repos/\{owner}/\{repo}/issues/\{number}/labels",
    ToJson::to_json(obj),
  )
}

///|
/// Issue comment.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Comment {
  id : Double
  body : String
  html_url : String
}

///|
pub impl Show for Comment with fn output(self, logger) {
  logger.write_string("{id: ")
  logger.write_string(@debug.to_string(self.id))
  logger.write_string(", body: ")
  logger.write_string(@debug.to_string(self.body))
  logger.write_string(", html_url: ")
  logger.write_string(@debug.to_string(self.html_url))
  logger.write_string("}")
}

///|
/// List comments on an issue.
pub async fn list_comments(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
) -> Array[Comment] {
  let json = client.get_json(
    "/repos/\{owner}/\{repo}/issues/\{number}/comments",
  )
  @json.from_json(json)
}

///|
/// Add a comment to an issue.
pub async fn create_comment(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
  body : String,
) -> Comment {
  let obj : Map[String, Json] = { "body": ToJson::to_json(body) }
  let json = client.post_json(
    "/repos/\{owner}/\{repo}/issues/\{number}/comments",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}
