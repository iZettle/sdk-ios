source "https://rubygems.org"

gem "fastlane", ">= 2.219.0"

# fastlane's dependency chain (commander -> highline) requires these without declaring
# them explicitly. They shipped as Ruby stdlib by default until Ruby 3.4/4.0, so they
# must now be listed here to avoid `cannot load such file` errors on newer Ruby.
gem "abbrev"
gem "logger"
gem "mutex_m"
gem "benchmark"