locals {
  project_owners = [{
    gcp_email   = "aj@quantile.co"
    gh_username = "aj-welch"
  }]
  project_members = []
}

module "hindsight" {
  source = "git::https://github.com/quantile-co/factory.git//tf/modules/project/hindsight?ref=cfd80679d22a7f0c6c6c4a259f65c6d357058963"

  providers = {
    restful = restful.hindsight
  }

  bank_id = "quantile-co--github"
  name    = "quantile-co/.github"
}

# trivy:ignore:AVD-GIT-0001
module "gh" {
  source = "git::https://github.com/quantile-co/factory.git//tf/modules/project/github?ref=f038b5f9d06666e553f094583e6c965be783b4bf"

  allowed_action_patterns = [
    "quantile-co/factory/.github/workflows/*@*",
    "cachix/install-nix-action@13d8dd58da0234aa297dedd986986ccb8e7f3e24",
    "cachix/cachix-action@38b082610b782e7e93e209c35fd730d399dee866",
    "namespacelabs/nscloud-cache-action@1124a6f3ce44e5cf84cc22111530961f4d2a15f9",
    "cachix/install-nix-action@448cde739abec1eaf0646249e3d25bb8d9bc7702",
    "cachix/install-nix-action@75c75c31ebece974e48ebc36b4ad125bd97bd97b",
    "cachix/install-nix-action@3dc140bfc76c49fbd4dd958429132e3746bcb086",
    "quantile-co/factory/.github/actions/otel@fc58a07d1184b9216f0a27e5b36bec80cf5a6b0b",
  ]

  repo_name       = ".github"
  description     = "Quantile organization profile."
  visibility      = "public"
  has_issues      = true
  owners          = [for person in local.project_owners : person.gh_username]
  members         = [for person in local.project_members : person.gh_username]
  required_checks = ["All"]
  environments    = ["prod"]
}

module "gcp" {
  source = "git::https://github.com/quantile-co/factory.git//tf/modules/project/gcp?ref=cbba4a5e46361f9951076cd890dbc1115ff51347"

  project_prefix    = "github"
  folder_id         = "145094075590"
  billing_account   = "0120D4-52D1E2-9C3D0D"
  tf_state_location = "US"
  wif_pool          = var.gcp_wif_pool
  owners            = [for person in local.project_owners : person.gcp_email]
  members           = [for person in local.project_members : person.gcp_email]

  github_repository = { owner_id = "215202076", full_name = "quantile-co/${module.gh.repo_name}" }
  gh_repo_id        = module.gh.repo_id
  gh_owner_ids      = module.gh.owner_ids
}
