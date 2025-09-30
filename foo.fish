# Fish completion script for foo wrapper command
# This delegates completion to the appropriate subcommand

function __fish_foo_needs_command
    # Check if we need to complete the subcommand (first argument)
    set -l cmd (commandline -opc)
    if test (count $cmd) -eq 1
        return 0
    end
    return 1
end

function __fish_foo_using_command
    # Check if we're past the first argument (completing subcommand args)
    set -l cmd (commandline -opc)
    if test (count $cmd) -gt 1
        return 0
    end
    return 1
end

# Complete the subcommand name (first argument)
complete -c foo -n __fish_foo_needs_command -a '(__fish_complete_command)'

## Delegate completions by reconstructing the full commandline and stripping leading 'foo'
function __fish_foo_delegate
    # Get the full commandline (including cursor position) as a string
    set -l cline (commandline -cp)

    # Remove leading 'foo' and any whitespace after it
    set -l new_cmdline (string replace -r '^\s*foo\s+' '' -- $cline)

    if test -z "$new_cmdline"
        return 1
    end

    # Ask fish to produce completions for the rewritten commandline
    # Suppress errors in case the underlying command has no completions
    complete -C "$new_cmdline" 2>/dev/null
end

# Use the delegate function as the source of completions for `foo` when
# completing anything after the subcommand name
complete -c foo -n __fish_foo_using_command -a '(__fish_foo_delegate)'
