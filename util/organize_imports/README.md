Organize Imports
================

Checks that the imports in all ActionScript files are sorted alphabetically, and sorts them on request. Each top-level package (e.g. 'flash', 'starling') gets its own block, separated by a blank line.

    util/organize_imports/organize_imports.rb          # check library, tests and samples
    util/organize_imports/organize_imports.rb --fix    # sort the imports
    util/organize_imports/organize_imports.rb FILE ... # check only the given files or folders

The exit code is 1 if unsorted imports were found (without `--fix`). The CI runs this check, too.

The pre-commit hook in `.githooks` sorts the imports of all staged files automatically. Claude Code activates it on session start; to use it yourself, run `git config core.hooksPath .githooks`.
