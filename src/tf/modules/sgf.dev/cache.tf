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
         and http.request.uri.path.extension eq ""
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
