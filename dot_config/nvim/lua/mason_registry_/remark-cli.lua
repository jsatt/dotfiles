return {
  schema = "registry+v1",
  name = "remark-cli",
  description = "remark CLI with remark-gfm for GitHub-flavored markdown.",
  homepage = "https://github.com/remarkjs/remark/tree/main/packages/remark-cli",
  licenses = { "MIT" },
  languages = { "Markdown" },
  categories = { "Formatter" },
  source = {
    id = "pkg:npm/remark-cli@12.0.1",
    extra_packages = { "remark-gfm" },
  },
  bin = {
    remark = "npm:remark",
  },
}
