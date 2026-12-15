#!/usr/bin/env ruby
# frozen_string_literal: true

# Rebuilds _data/open_source.json: every public repo (owned by someone else)
# that I have had a pull request merged into, with its current star count.
#
#   ruby script/refresh-open-source.rb
#
# Run weekly by .github/workflows/refresh-open-source.yml. New repos and orgs
# are picked up automatically from the PR search, so there is no list to keep.
# Only merged PRs count; commits pushed without a PR are not seen.
#
# Uses GITHUB_TOKEN when set (CI); works without one locally, just with
# GitHub's lower unauthenticated rate limit.

require "json"
require "net/http"
require "time"
require "uri"

ROOT = File.expand_path("..", __dir__)
OUT = File.join(ROOT, "_data", "open_source.json")
USER = ENV.fetch("GH_USER", "thevyasamit")

# Repos to leave off the site, as "owner/name".
EXCLUDE = [].freeze

def get(path)
  uri = URI("https://api.github.com#{path}")
  req = Net::HTTP::Get.new(uri)
  req["Accept"] = "application/vnd.github+json"
  req["User-Agent"] = "open-source-stats-refresh"
  req["Authorization"] = "Bearer #{ENV['GITHUB_TOKEN']}" if ENV["GITHUB_TOKEN"]
  res = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |h| h.request(req) }
  abort "GitHub API #{res.code} for #{path}: #{res.body[0, 200]}" unless res.is_a?(Net::HTTPSuccess)
  JSON.parse(res.body)
end

# 1. Every merged PR I authored, counted per repo (the search API caps at 1000).
pr_counts = Hash.new(0)
(1..10).each do |page|
  q = URI.encode_www_form_component("author:#{USER} type:pr is:merged")
  items = get("/search/issues?q=#{q}&per_page=100&page=#{page}")["items"]
  items.each { |i| pr_counts[i["repository_url"].split("/repos/").last] += 1 }
  break if items.size < 100
end

# 2. Current details for each repo. My own repos are left out: this is about
#    contributing to other people's projects.
repos = pr_counts.keys.sort.filter_map do |full|
  next if EXCLUDE.include?(full)
  next if full.split("/").first.casecmp?(USER)

  r = get("/repos/#{full}")
  next if r["private"]

  {
    "repo" => r["full_name"],
    "owner" => r["owner"]["login"],
    "url" => r["html_url"],
    "description" => r["description"],
    "stars" => r["stargazers_count"],
    "merged_prs" => pr_counts[full],
    "license" => r.dig("license", "spdx_id")
  }
end

repos.sort_by! { |r| [-r["stars"], -r["merged_prs"], r["repo"].downcase] }

data = {
  "updated_at" => Time.now.utc.strftime("%Y-%m-%d"),
  "total_stars" => repos.sum { |r| r["stars"] },
  "total_merged_prs" => repos.sum { |r| r["merged_prs"] },
  "repo_count" => repos.size,
  "org_count" => repos.map { |r| r["owner"] }.uniq.size,
  # Orgs ordered by the stars of the repos I contributed to there.
  "orgs" => repos.group_by { |r| r["owner"] }
                 .map { |o, rs| { "login" => o, "url" => "https://github.com/#{o}", "stars" => rs.sum { |r| r["stars"] } } }
                 .sort_by { |o| [-o["stars"], o["login"].downcase] },
  "repos" => repos
}

File.write(OUT, "#{JSON.pretty_generate(data)}\n")
puts "#{data['total_stars']} stars, #{data['repo_count']} repos, " \
     "#{data['org_count']} orgs, #{data['total_merged_prs']} merged PRs -> #{OUT}"
