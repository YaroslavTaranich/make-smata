# Offline regression test for the actual job predicate. Accept only AND of equalities.
require "yaml"
workflow = YAML.safe_load(File.read(".github/workflows/deploy.yml"))
events = workflow["on"] || workflow.fetch(true) # YAML 1.1
input = events.fetch("workflow_dispatch").fetch("inputs").fetch("publish")
abort unless input["type"] == "boolean" && input["default"] == false
jobs = workflow.fetch("jobs")
job = jobs.fetch("publish")
abort unless workflow["permissions"] == {"contents" => "read"}
abort unless job["permissions"] == {"contents" => "read", "packages" => "write"}
abort unless job["environment"] == "ghcr-release" && job["needs"].sort == %w[image verify]
jobs.each do |name, data|
  if name != "publish"
    abort if data.key?("permissions") || data.to_s.match?(/login|--push|upload-artifact|\.sh publish/)
  end
  data.fetch("steps").each do |step|
    next unless step["uses"]
    abort unless step["uses"].match?(/@[a-f0-9]{40}\z/)
    abort if step["uses"].start_with?("actions/checkout@") && step.dig("with", "ref") != '${{ github.sha }}'
  end
end

conditions = job.fetch("if").strip.split(/\s*&&\s*/).map do |expr|
  match = /\A([\w.]+) == (true|'([^']+)')\z/.match(expr) or abort expr
  [match[1], match[3] || true]
end
allows = ->(context) { conditions.all? { |key, value| context[key] == value } }
valid = {
  "github.event_name" => "workflow_dispatch",
  "github.repository" => "YaroslavTaranich/make-smata",
  "github.ref" => "refs/heads/main",
  "github.ref_protected" => true,
  "inputs.publish" => true,
  "vars.MAKE_SMETA_PUBLISH" => "true",
  "needs.verify.result" => "success",
  "needs.image.result" => "success"
}
abort unless allows.call(valid)
valid.each_key do |key|
  abort key if allows.call(valid.reject { |k, _| k == key })
  abort key if allows.call(valid.merge(key => false))
end
{
  "github.event_name" => %w[push pull_request],
  "github.ref" => %w[refs/heads/topic refs/tags/main],
  "vars.MAKE_SMETA_PUBLISH" => ["false", ""],
  "needs.verify.result" => %w[failure cancelled],
  "needs.image.result" => %w[failure skipped]
}.each do |key, values|
  values.each { |value| abort value if allows.call(valid.merge(key => value)) }
end
puts "Release conditions passed"
