///|
/// A git reference (flattened from nested GitHub response).
#derive(Debug, Eq)
pub struct Ref {
  ref_ : String
  object_sha : String
  object_type : String
}

///|
pub impl Show for Ref with fn output(self, logger) {
  logger.write_string("{ref_: ")
  logger.write_string(@debug.to_string(self.ref_))
  logger.write_string(", object_sha: ")
  logger.write_string(@debug.to_string(self.object_sha))
  logger.write_string(", object_type: ")
  logger.write_string(@debug.to_string(self.object_type))
  logger.write_string("}")
}

///|
pub impl @json.FromJson for Ref with fn from_json(json, path) {
  guard json is Json::Object(obj) else {
    raise @json.JsonDecodeError((path, "expected object for Ref"))
  }
  let ref_ = match obj.get("ref") {
    Some(Json::String(s)) => s
    _ => raise @json.JsonDecodeError((path, "missing ref"))
  }
  let inner = match obj.get("object") {
    Some(Json::Object(o)) => o
    _ => raise @json.JsonDecodeError((path, "missing object"))
  }
  let object_sha = match inner.get("sha") {
    Some(Json::String(s)) => s
    _ => raise @json.JsonDecodeError((path, "missing sha"))
  }
  let object_type = match inner.get("type") {
    Some(Json::String(s)) => s
    _ => raise @json.JsonDecodeError((path, "missing type"))
  }
  { ref_, object_sha, object_type, }
}

///|
pub impl ToJson for Ref with fn to_json(self) {
  let inner : Map[String, Json] = {
    "sha": ToJson::to_json(self.object_sha),
    "type": ToJson::to_json(self.object_type),
  }
  let obj : Map[String, Json] = {
    "ref": ToJson::to_json(self.ref_),
    "object": ToJson::to_json(inner),
  }
  ToJson::to_json(obj)
}

///|
/// Get a reference (e.g. "heads/main").
pub async fn get_ref(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  ref_ : String,
) -> Ref {
  let json = client.get_json("/repos/\{owner}/\{repo}/git/ref/\{ref_}")
  @json.from_json(json)
}

///|
/// Create a reference (e.g. "refs/heads/new-branch").
pub async fn create_ref(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  ref_ : String,
  sha : String,
) -> Ref {
  let obj : Map[String, Json] = {
    "ref": ToJson::to_json(ref_),
    "sha": ToJson::to_json(sha),
  }
  let json = client.post_json(
    "/repos/\{owner}/\{repo}/git/refs",
    ToJson::to_json(obj),
  )
  @json.from_json(json)
}

///|
/// Delete a reference (e.g. "heads/branch-name").
pub async fn delete_ref(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  ref_ : String,
) -> Unit {
  let _ = client.delete("/repos/\{owner}/\{repo}/git/refs/\{ref_}")
}

///|
/// A git commit.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Commit {
  sha : String
  message : String
}

///|
pub impl Show for Commit with fn output(self, logger) {
  logger.write_string("{sha: ")
  logger.write_string(@debug.to_string(self.sha))
  logger.write_string(", message: ")
  logger.write_string(@debug.to_string(self.message))
  logger.write_string("}")
}

///|
/// Get a commit.
pub async fn get_commit(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  sha : String,
) -> Commit {
  let json = client.get_json("/repos/\{owner}/\{repo}/git/commits/\{sha}")
  @json.from_json(json)
}

///|
/// A tree entry.
#derive(Debug, Eq, FromJson, ToJson)
pub struct TreeEntry {
  path : String
  mode : String
  sha : String
}

///|
pub impl Show for TreeEntry with fn output(self, logger) {
  logger.write_string("{path: ")
  logger.write_string(@debug.to_string(self.path))
  logger.write_string(", mode: ")
  logger.write_string(@debug.to_string(self.mode))
  logger.write_string(", sha: ")
  logger.write_string(@debug.to_string(self.sha))
  logger.write_string("}")
}

///|
/// Tree response.
#derive(Debug, Eq, FromJson, ToJson)
pub struct Tree {
  sha : String
  tree : Array[TreeEntry]
}

///|
pub impl Show for Tree with fn output(self, logger) {
  logger.write_string("{sha: ")
  logger.write_string(@debug.to_string(self.sha))
  logger.write_string(", tree: ")
  logger.write_string(@debug.to_string(self.tree))
  logger.write_string("}")
}

///|
/// Get a tree.
pub async fn get_tree(
  client : @client.GitHubClient,
  owner : String,
  repo : String,
  sha : String,
  recursive? : Bool,
) -> Tree {
  let mut url = "/repos/\{owner}/\{repo}/git/trees/\{sha}"
  match recursive {
    Some(true) => url = url + "?recursive=1"
    _ => ()
  }
  let json = client.get_json(url)
  @json.from_json(json)
}
