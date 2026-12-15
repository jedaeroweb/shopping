lock "~> 3.20.1"

set :application, "shopping"
set :repo_url, "git@github.com:jedaeroweb/shopping.git"
set :branch, "main"
set :deploy_to, "/home/deploy/shopping"

set :rbenv_type, :user
set :rbenv_ruby, "3.3.4"

# Gems are shared with the other projects on this server.
set :bundle_path, "/usr/local/bundle"

# config/database.yml comes from the repository (it holds no secrets).
# The SQLite databases and uploaded images live in storage/.
append :linked_files, "config/master.key"
append :linked_dirs, "log", "storage", "tmp/pids", "tmp/cache", "tmp/sockets", "public/assets"

# Propshaft manifest only: shared/public/assets still holds Sprockets manifests from the old app.
set :assets_manifests, -> { [ release_path.join("public", fetch(:assets_prefix), ".manifest.json") ] }

set :keep_releases, 3
