# frozen_string_literal: true

require 'fileutils'
require 'minitest/autorun'
require 'open3'
require 'rbconfig'
require 'tmpdir'
require_relative '../lib/md_link_check'

class MdLinkCheckTest < Minitest::Test
  def with_files(files)
    Dir.mktmpdir do |dir|
      files.each do |name, content|
        path = File.join(dir, name)
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, content)
      end
      yield dir
    end
  end

  def test_finds_missing_relative_links_with_line_numbers
    with_files(
      'README.md' => "[ok](docs/a.md)\n[bad](docs/missing.md)\n",
      'docs/a.md' => "# a\n"
    ) do |dir|
      problems = MdLinkCheck.check_file(File.join(dir, 'README.md'))

      assert_equal [{ line: 2, target: 'docs/missing.md' }], problems
    end
  end

  def test_ignores_external_anchors_and_code_fences
    content = <<~MD
      [site](https://example.test/page)
      [mail](mailto:hi@example.test)
      [anchor](#section)
      [image](pic.png)
      ```
      [fake](does-not-exist.md)
      ```
    MD
    with_files('README.md' => content) do |dir|
      assert_equal [{ line: 4, target: 'pic.png' }], MdLinkCheck.check_file(File.join(dir, 'README.md'))
    end
  end

  def test_strict_cli_exit_code
    with_files('README.md' => "[bad](nope.md)\n") do |dir|
      path = File.join(dir, 'README.md')
      cli = File.expand_path('../bin/md_link_check', __dir__)

      out, = Open3.capture2(RbConfig.ruby, cli, path)
      assert_includes out, 'missing nope.md'
      assert_includes out, '1 broken link(s)'

      _out, _err, status = Open3.capture3(RbConfig.ruby, cli, path, '--strict')
      assert_equal 1, status.exitstatus
    end
  end
end
