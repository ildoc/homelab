# frozen_string_literal: true

updated = 0

Project.find_each do |project|
  policy = project.container_expiration_policy || project.build_container_expiration_policy
  policy.assign_attributes(
    enabled: project.container_repositories.exists?,
    cadence: '1d',
    keep_n: 5,
    older_than: '14d',
    name_regex: '.*',
    name_regex_keep: nil
  )

  next unless policy.new_record? || policy.changed?

  policy.save!
  updated += 1
end

puts "#{Time.now.utc.iso8601} container registry cleanup policies updated: #{updated}" if updated.positive?
