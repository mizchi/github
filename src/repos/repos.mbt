///|
/// Repository information.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Repository {
  id : Double
  name : String
  full_name : String
  default_branch : String
  html_url : String
  clone_url : String
}

///|
pub impl Show for Repository with fn output(self, logger) {
  logger.write_string("{id: ")
  logger.write_string(@debug.to_string(self.id))
  logger.write_string(", name: ")
  logger.write_string(@debug.to_string(self.name))
  logger.write_string(", full_name: ")
  logger.write_string(@debug.to_string(self.full_name))
  logger.write_string(", default_branch: ")
  logger.write_string(@debug.to_string(self.default_branch))
  logger.write_string(", html_url: ")
  logger.write_string(@debug.to_string(self.html_url))
  logger.write_string(", clone_url: ")
  logger.write_string(@debug.to_string(self.clone_url))
  logger.write_string("}")
}

///|
/// Get a repository.
pub async fn get(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
) -> Repository {
  let json = client.get_json("/repos/\{owner}/\{repo}")
  @json.from_json(json)
}

///|
/// File content from a repository.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Content {
  name : String
  path : String
  sha : String
  content : String?
  encoding : String?
}

///|
pub impl Show for Content with fn output(self, logger) {
  logger.write_string("{name: ")
  logger.write_string(@debug.to_string(self.name))
  logger.write_string(", path: ")
  logger.write_string(@debug.to_string(self.path))
  logger.write_string(", sha: ")
  logger.write_string(@debug.to_string(self.sha))
  logger.write_string(", content: ")
  logger.write_string(@debug.to_string(self.content))
  logger.write_string(", encoding: ")
  logger.write_string(@debug.to_string(self.encoding))
  logger.write_string("}")
}

///|
/// Get file content at a path.
pub async fn get_content(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  path : String,
  ref_? : String,
) -> Content {
  let mut url = "/repos/\{owner}/\{repo}/contents/\{path}"
  match ref_ {
    Some(r) => url = url + "?ref=\{r}"
    None => ()
  }
  let json = client.get_json(url)
  @json.from_json(json)
}

///|
/// Branch information.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Branch {
  name : String
}

///|
pub impl Show for Branch with fn output(self, logger) {
  logger.write_string("{name: ")
  logger.write_string(@debug.to_string(self.name))
  logger.write_string("}")
}

///|
/// A git tag.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Tag {
  name : String
  zipball_url : String
  tarball_url : String
}

///|
pub impl Show for Tag with fn output(self, logger) {
  logger.write_string("{name: ")
  logger.write_string(@debug.to_string(self.name))
  logger.write_string(", zipball_url: ")
  logger.write_string(@debug.to_string(self.zipball_url))
  logger.write_string(", tarball_url: ")
  logger.write_string(@debug.to_string(self.tarball_url))
  logger.write_string("}")
}

///|
/// List tags.
pub async fn list_tags(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  per_page? : Int32,
) -> Array[Tag] {
  let pp = per_page.unwrap_or(30)
  let json = client.get_json("/repos/\{owner}/\{repo}/tags?per_page=\{pp}")
  @json.from_json(json)
}

///|
/// A release.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Release {
  id : Double
  tag_name : String
  name : String?
  body : String?
  draft : Bool
  prerelease : Bool
  html_url : String
}

///|
pub impl Show for Release with fn output(self, logger) {
  logger.write_string("{id: ")
  logger.write_string(@debug.to_string(self.id))
  logger.write_string(", tag_name: ")
  logger.write_string(@debug.to_string(self.tag_name))
  logger.write_string(", name: ")
  logger.write_string(@debug.to_string(self.name))
  logger.write_string(", body: ")
  logger.write_string(@debug.to_string(self.body))
  logger.write_string(", draft: ")
  logger.write_string(@debug.to_string(self.draft))
  logger.write_string(", prerelease: ")
  logger.write_string(@debug.to_string(self.prerelease))
  logger.write_string(", html_url: ")
  logger.write_string(@debug.to_string(self.html_url))
  logger.write_string("}")
}

///|
/// List releases.
pub async fn list_releases(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  per_page? : Int32,
) -> Array[Release] {
  let pp = per_page.unwrap_or(30)
  let json = client.get_json("/repos/\{owner}/\{repo}/releases?per_page=\{pp}")
  @json.from_json(json)
}

///|
/// Get the latest release.
pub async fn get_latest_release(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
) -> Release {
  let json = client.get_json("/repos/\{owner}/\{repo}/releases/latest")
  @json.from_json(json)
}

///|
/// Create a release.
pub async fn create_release(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  tag_name : String,
  name? : String,
  body? : String,
  draft? : Bool,
  prerelease? : Bool,
) -> Release {
  let obj : Map[String, Json] = { "tag_name": ToJson::to_json(tag_name) }
  match name {
    Some(n) => obj.set("name", ToJson::to_json(n))
    None => ()
  }
  match body {
    Some(b) => obj.set("body", ToJson::to_json(b))
    None => ()
  }
  match draft {
    Some(d) => obj.set("draft", ToJson::to_json(d))
    None => ()
  }
  match prerelease {
    Some(p) => obj.set("prerelease", ToJson::to_json(p))
    None => ()
  }
  let json = client.post_json(
    "/repos/\{owner}/\{repo}/releases",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}

///|
/// A file changed in a comparison.
#derive(Debug, Eq, FromJson, ToJson)
pub struct CompareFile {
  filename : String
  status : String
  additions : Int32
  deletions : Int32
}

///|
pub impl Show for CompareFile with fn output(self, logger) {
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
/// Comparison between two refs.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Comparison {
  status : String
  ahead_by : Int32
  behind_by : Int32
  total_commits : Int32
  files : Array[CompareFile]
}

///|
pub impl Show for Comparison with fn output(self, logger) {
  logger.write_string("{status: ")
  logger.write_string(@debug.to_string(self.status))
  logger.write_string(", ahead_by: ")
  logger.write_string(@debug.to_string(self.ahead_by))
  logger.write_string(", behind_by: ")
  logger.write_string(@debug.to_string(self.behind_by))
  logger.write_string(", total_commits: ")
  logger.write_string(@debug.to_string(self.total_commits))
  logger.write_string(", files: ")
  logger.write_string(@debug.to_string(self.files))
  logger.write_string("}")
}

///|
/// Compare two commits/branches/tags.
pub async fn compare(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  base : String,
  head : String,
) -> Comparison {
  let json = client.get_json(
    "/repos/\{owner}/\{repo}/compare/\{base}...\{head}",
  )
  @json.from_json(json)
}

///|
/// List branches.
pub async fn list_branches(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
) -> Array[Branch] {
  let json = client.get_json("/repos/\{owner}/\{repo}/branches")
  @json.from_json(json)
}
