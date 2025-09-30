#!/usr/bin/env bash
# Bash completion script for foo wrapper command
# This delegates completion to the appropriate subcommand

_foo_completion() {
    local cur prev words cword
    _init_completion || return
    
    # If we're completing the first argument (the subcommand itself)
    if [ $cword -eq 1 ]; then
        # Complete with available commands in PATH
        COMPREPLY=($(compgen -c -- "$cur"))
        return 0
    fi
    
    # We're completing arguments for the subcommand
    local subcommand="${words[1]}"
    
    # Try to find and invoke the completion function for the subcommand
    # First, try to load completions for the subcommand if not already loaded
    _completion_loader "$subcommand" 2>/dev/null || true
    
    # Find the completion function for the subcommand
    local completion_func
    completion_func=$(complete -p "$subcommand" 2>/dev/null | sed -n 's/.*-F \([^ ]*\).*/\1/p')
    
    if [ -n "$completion_func" ]; then
        # Adjust the command line to make it look like we're completing the subcommand directly
        # Remove "foo" from the beginning
        local new_words=("${words[@]:1}")
        local new_cword=$((cword - 1))
        
        # Temporarily override COMP_* variables
        local COMP_LINE="${COMP_LINE#*foo }"
        local COMP_POINT=$((COMP_POINT - ${#words[0]} - 1))
        local COMP_WORDS=("${new_words[@]}")
        local COMP_CWORD=$new_cword
        
        # Save original values
        local orig_words=("${words[@]}")
        local orig_cword=$cword
        
        # Set up the environment for the subcommand's completion
        words=("${new_words[@]}")
        cword=$new_cword
        
        # Call the completion function
        $completion_func "$subcommand" "$cur" "$prev"
        
        # Restore original values (though they might not be needed after)
        words=("${orig_words[@]}")
        cword=$orig_cword
    else
        # Fallback to default filename completion
        _filedir
    fi
    
    return 0
}

complete -F _foo_completion foo
