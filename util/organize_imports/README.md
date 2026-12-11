Organize Imports
================

Checks that the imports in all ActionScript files are sorted alphabetically and that all of them are used; on request, it sorts them and removes the unused ones. Each top-level package (e.g. 'flash', 'starling') gets its own block, separated by a blank line.

    util/organize_imports/organize_imports.rb          # check library, tests and samples
    util/organize_imports/organize_imports.rb --fix    # sort the imports, remove unused ones
    util/organize_imports/organize_imports.rb FILE ... # check only the given files or folders

The exit code is 1 if unsorted or unused imports were found (without `--fix`). The CI runs this check, too.

An import counts as used if its name appears anywhere else in the file. A name that is only mentioned in a comment counts as well, so a few unused imports may slip through; but a used import is never removed.

The pre-commit hook in `.githooks` organizes the imports of all staged files automatically. Claude Code activates it on session start; to use it yourself, run `git config core.hooksPath .githooks`.

To test the script itself, run `util/organize_imports/organize_imports_test.rb`.
