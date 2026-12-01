///|
/// A pull request.
#derive(Debug, Eq, FromJson, ToJson)
pub struct PullRequest {
  id : Double
  number : Int32
  title : String
  body : String?
  state : String
  html_url : String
  head_ref : String?
  base_ref : String?
  mergeable : Bool?
}

///|
pub impl Show for PullRequest with fn output(self, logger) {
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
  logger.write_string(", head_ref: ")
  logger.write_string(@debug.to_string(self.head_ref))
  logger.write_string(", base_ref: ")
  logger.write_string(@debug.to_string(self.base_ref))
  logger.write_string(", mergeable: ")
  logger.write_string(@debug.to_string(self.mergeable))
  logger.write_string("}")
}

///|
/// List pull requests.
pub async fn list(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  state? : String,
  per_page? : Int32,
) -> Array[PullRequest] {
  let s = state.unwrap_or("open")
  let pp = per_page.unwrap_or(30)
  let json = client.get_json(
    "/repos/\{owner}/\{repo}/pulls?state=\{s}&per_page=\{pp}",
  )
  @json.from_json(json)
}

///|
/// Get a single pull request.
pub async fn get(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
) -> PullRequest {
  let json = client.get_json("/repos/\{owner}/\{repo}/pulls/\{number}")
  @json.from_json(json)
}

///|
/// Create a pull request.
pub async fn create(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  title : String,
  head : String,
  base : String,
  body? : String,
) -> PullRequest {
  let obj : Map[String, Json] = {
    "title": ToJson::to_json(title),
    "head": ToJson::to_json(head),
    "base": ToJson::to_json(base),
  }
  match body {
    Some(b) => obj.set("body", ToJson::to_json(b))
    None => ()
  }
  let json = client.post_json(
    "/repos/\{owner}/\{repo}/pulls",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}

///|
/// Update a pull request.
pub async fn update(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
  title? : String,
  body? : String,
  state? : String,
  base? : String,
) -> PullRequest {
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
  match base {
    Some(b) => obj.set("base", ToJson::to_json(b))
    None => ()
  }
  let json = client.patch_json(
    "/repos/\{owner}/\{repo}/pulls/\{number}",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}

///|
/// A review on a pull request.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Review {
  id : Double
  state : String
  body : String?
}

///|
pub impl Show for Review with fn output(self, logger) {
  logger.write_string("{id: ")
  logger.write_string(@debug.to_string(self.id))
  logger.write_string(", state: ")
  logger.write_string(@debug.to_string(self.state))
  logger.write_string(", body: ")
  logger.write_string(@debug.to_string(self.body))
  logger.write_string("}")
}

///|
/// List reviews on a pull request.
pub async fn list_reviews(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
) -> Array[Review] {
  let json = client.get_json("/repos/\{owner}/\{repo}/pulls/\{number}/reviews")
  @json.from_json(json)
}

///|
/// Request reviewers for a pull request.
pub async fn request_reviewers(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
  reviewers : Array[String],
) -> Json {
  let obj : Map[String, Json] = { "reviewers": ToJson::to_json(reviewers) }
  client.post_json(
    "/repos/\{owner}/\{repo}/pulls/\{number}/requested_reviewers",
    ToJson::to_json(obj),
  )
}

///|
/// File changed in a pull request.
#derive(Debug, Eq, FromJson, ToJson)
pub struct PullFile {
  filename : String
  status : String
  additions : Int32
  deletions : Int32
}

///|
pub impl Show for PullFile with fn output(self, logger) {
  logger.write_string("{filename: ")
  logger.write_string(@debug.to_string(self.filename))
  logger.write_string(", status: ")
  logger.write_string(@debug.to_string(self.status))
  logger.write_string(", additions: ")
  logger.write_string(@debug.to_string(self.additions))
  logger.write_string(", deletions: ")
  logger.write_string(@debug.to_string(self.deletions))
  logger.write_string("}")
}

///|
/// List files changed in a pull request.
pub async fn list_files(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
) -> Array[PullFile] {
  let json = client.get_json("/repos/\{owner}/\{repo}/pulls/\{number}/files")
  @json.from_json(json)
}

///|
/// Merge a pull request.
pub async fn merge(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  number : Int32,
  merge_method? : String,
) -> Json {
  let obj : Map[String, Json] = Map([])
  match merge_method {
    Some(m) => obj.set("merge_method", ToJson::to_json(m))
    None => ()
  }
  client.put_json(
    "/repos/\{owner}/\{repo}/pulls/\{number}/merge",
    ToJson::to_json(obj),
  )
}
