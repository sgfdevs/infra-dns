resource "cloudflare_ruleset" "cache" {
  zone_id = var.zone_id
  name    = "Cache settings"
  kind    = "zone"
  phase   = "http_request_cache_settings"

  rules = [
    {
      ref         = "sgf_dev_public_pages"
      description = "Respect public page cache headers on the Springfield Devs frontend"
      action      = "set_cache_settings"
      expression = trimspace(<<-EXPR
        (http.host in {"www.sgf.dev" "staging.sgf.dev"}
         and ssl
         and http.request.method eq "GET"
         and http.request.uri.path.extension eq ""
         and not starts_with(http.request.uri.path, "/api/")
         and not starts_with(http.request.uri.path, "/health/")
         and not starts_with(http.request.uri.path, "/_app/")
         and (http.request.uri.query eq "" or starts_with(http.request.uri.query, "skills="))
         and not http.request.headers.truncated
         and http.cookie eq ""
         and not any(http.request.headers["authorization"][*] ne "")
         and not any(http.request.headers["preview"][*] ne ""))
      EXPR
      )
      action_parameters = {
        cache = true
        edge_ttl = {
          mode = "bypass_by_default"
        }
        browser_ttl = {
          mode = "respect_origin"
        }
      }
    }
  ]
}
