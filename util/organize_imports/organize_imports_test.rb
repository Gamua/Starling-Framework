#!/usr/bin/env ruby

#	Organize Imports
#	Copyright Gamua GmbH. All Rights Reserved.
#
#	This program is free software. You can redistribute and/or modify it
#	in accordance with the terms of the accompanying license agreement.

require 'minitest/autorun'
require 'open3'
require 'tmpdir'

class OrganizeImportsTest < Minitest::Test
  SCRIPT = File.expand_path('organize_imports.rb', __dir__)

  def setup
    @dir = Dir.mktmpdir
    @file = File.join(@dir, 'Sample.as')
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def run_script(*args)
    output, status = Open3.capture2e('ruby', SCRIPT, *args, @file)
    [output, status.exitstatus]
  end

  def write_class(imports, body)
    File.write(@file, "package\n{\n#{imports}\n    public class Sample\n    {\n#{body}\n    }\n}\n")
  end

  def test_accepts_organized_imports
    write_class("    import flash.geom.Point;\n\n    import starling.display.Sprite;\n",
                '        private var _p:Point; private var _s:Sprite;')

    output, status = run_script
    assert_equal 0, status, output
  end

  def test_sorts_imports_into_blocks
    write_class("    import starling.display.Sprite;\n    import flash.geom.Point;\n",
                '        private var _p:Point; private var _s:Sprite;')

    output, status = run_script
    assert_equal 1, status
    assert_includes output, "Unsorted imports: #{@file}"

    run_script('--fix')
    assert_includes File.read(@file),
                    "    import flash.geom.Point;\n\n    import starling.display.Sprite;\n"
  end

  def test_reports_and_removes_unused_import
    write_class("    import flash.geom.Point;\n    import flash.geom.Rectangle;\n",
                '        private var _p:Point;')

    output, status = run_script
    assert_equal 1, status
    assert_includes output, "Unused import 'flash.geom.Rectangle': #{@file}"
    refute_includes output, 'flash.geom.Point'

    run_script('--fix')
    source = File.read(@file)
    assert_includes source, 'import flash.geom.Point;'
    refute_includes source, 'Rectangle'
  end

  def test_matches_whole_names_only
    write_class("    import flash.geom.Matrix;\n    import flash.geom.Matrix3D;\n",
                '        private var _m:Matrix3D;')

    output, _ = run_script
    assert_includes output, "Unused import 'flash.geom.Matrix': #{@file}"
    refute_includes output, "'flash.geom.Matrix3D'"
  end

  def test_removes_block_separator_of_emptied_block
    write_class("    import flash.geom.Point;\n\n    import starling.display.Sprite;\n",
                '        private var _s:Sprite;')

    run_script('--fix')
    assert_includes File.read(@file), "{\n    import starling.display.Sprite;\n\n    public class"
  end

  def test_removes_blank_line_after_emptied_import_region
    write_class("    import flash.geom.Point;\n", '')

    run_script('--fix')
    assert_includes File.read(@file), "{\n    public class"
  end

  def test_keeps_wildcard_imports
    write_class("    import flash.geom.*;\n", '')

    output, status = run_script
    assert_equal 0, status, output
  end
end
