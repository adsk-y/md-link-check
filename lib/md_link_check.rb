# frozen_string_literal: true

# Find Markdown links whose relative target does not exist on disk.
module MdLinkCheck
  LINK_RE = /!?\[[^\]]*\]\(([^)\s]+)(?:\s+"[^"]*")?\)/.freeze
  FENCE_RE = /^\s*(`{3,}|~{3,})/.freeze
  EXTERNAL_PREFIXES = %w[http:// https:// mailto: tel: data:].freeze

  # Returns an array of hashes: { line: Integer, target: String }.
  def self.check_file(path)
    base = File.dirname(File.expand_path(path))
    problems = []
    line_no = 0
    in_fence = false

    File.readlines(path, chomp: true).each do |line|
      line_no += 1
      fence = line[FENCE_RE, 1]
      if fence
        in_fence = !in_fence
        next
      end
      next if in_fence

      line.scan(LINK_RE) do |match|
        target = match[0]
        next if EXTERNAL_PREFIXES.any? { |prefix| target.start_with?(prefix) }

        target = target.split('#', 2).first
        next if target.nil? || target.empty?

        problems << { line: line_no, target: target } unless File.exist?(File.expand_path(target, base))
      end
    end

    problems
  end

  def self.external?(target)
    EXTERNAL_PREFIXES.any? { |prefix| target.start_with?(prefix) }
  end

  def self.report(path, problems)
    problems.map do |problem|
      "#{path}:#{problem[:line]}: missing #{problem[:target]}"
    end
  end
end
