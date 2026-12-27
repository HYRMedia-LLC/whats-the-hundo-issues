# Checks that GitHub can read each issue form and that each form routes its report to an app.
require "yaml"

root = File.expand_path("..", __dir__)
sync = YAML.load_file("#{root}/.github/workflows/sync-private-issue.yml")
routes = sync["jobs"].values.map { |job| job["with"]["route_label"] }
forms = Dir["#{root}/.github/ISSUE_TEMPLATE/*.yml"].reject { |path| path.end_with?("/config.yml") }

form_labels = forms.flat_map do |path|
  form = YAML.load_file(path)
  abort "#{path}: the form has no fields" unless form["body"].any? { |field| field["type"] != "markdown" }
  labels = Array(form["labels"]) & routes
  abort "#{path}: the form must add one of these labels: #{routes.join(", ")}" if labels.empty?
  labels
end

missing = routes - form_labels
abort "No form adds these labels: #{missing.join(", ")}" unless missing.empty?

config = "#{root}/.github/ISSUE_TEMPLATE/config.yml"
unless File.exist?(config) && YAML.load_file(config)["blank_issues_enabled"] == false
  abort "config.yml must set blank_issues_enabled to false, because a blank issue has no label"
end

puts "#{forms.length} issue forms are correct."
