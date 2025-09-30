# foo - Wrapper Command with Completion Delegation

A prototype wrapper shell command that can invoke arbitrary subcommands and delegates shell completion to those subcommands.

## Quick demo (no side effects)

If you just want to try `foo` and its completion behavior temporarily without changing your system files, follow these short steps for your shell. These commands only affect the current shell session and leave no lasting changes.

Note: run these in the same shell session where you'll try completion.

Bash:

```bash
# Make the wrapper usable in this session
export PATH="$PWD:$PATH"

# Load the prototype completion into the current shell only
source "$PWD/foo-completion.bash"

# Try completing: press TAB where indicated
# foo git g<TAB>
```

Zsh:

```zsh
fpath=("$PWD" $fpath)
autoload -Uz compinit && compinit

# Try completing: press TAB where indicated
# foo git g<TAB>
```

Fish:

```fish
# Make the wrapper available in this session (adds current dir to PATH)
set -x PATH "$PWD" $PATH

# Source the completion file into the current session
source "$PWD/foo.fish"

# Try completing: press TAB where indicated
# foo git g<TAB>
```

## Usage

### Basic execution

Use `foo` to run any command:

```bash
foo git status
foo ls -la
foo python --version
```

### Completion examples

Try these to test completion (press TAB where indicated):

```bash
# Complete available commands
foo g<TAB>

# Complete git subcommands
foo git ch<TAB>

# Complete git branch names
foo git checkout <TAB>

# Complete file paths
foo cat /etc/hos<TAB>

# Complete Python module names (if you have appropriate completion)
foo python -m <TAB>
```

## How the completion delegation works

### Bash

The Bash completion script:

1. Detects if you're completing the first argument (the subcommand name)
2. If so, completes with all available commands in PATH
3. If completing subsequent arguments, it finds the completion function for the subcommand
4. Manipulates the completion variables to make it appear as if you're completing the subcommand directly
5. Invokes the subcommand's completion function

### Zsh

The Zsh completion script:

1. Uses `_command_names` to complete the subcommand name
2. For subsequent arguments, shifts the words array to remove "foo"
3. Calls `_normal` which invokes the standard completion system for the subcommand

This is the cleanest implementation because Zsh's completion system is designed for this kind of delegation.

### Fish

The Fish completion script:

1. Completes the subcommand name using `__fish_complete_command`
2. For subsequent arguments, reconstructs the command line without "foo"
3. Uses `complete -C` to get completions for the reconstructed command line

## Testing

You can test the completion delegation with common commands:

1. **Git completion test**:

   ```bash
   foo git g<TAB>
   # Should show: gc, grep, etc.
   ```

2. **Git branch completion test**:

   ```bash
   foo git checkout <TAB>
   # Should show available branches
   ```

3. **Command completion test**:

   ```bash
   foo py<TAB>
   # Should show: python, python3, etc.
   ```

## Limitations

- **Bash**: Requires `bash-completion` package for `_init_completion` and `_completion_loader` functions
- **Zsh**: Requires the completion system to be initialized (`compinit`)
- **Fish**: Fish 3.0+ recommended for best results
- Some complex completions might not work perfectly if they rely on specific shell state or environment variables
- Completions that check the binary name (`$0` or `COMP_WORDS[0]`) might not work correctly

## Extending

This is a prototype that can be extended in various ways:

- Add a whitelist/blacklist of allowed subcommands
- Add command aliases (e.g., `foo py` → `python`)
- Add logging or profiling
- Add environment variable injection
- Add configuration file support

## License

This is a prototype for educational and demonstration purposes.
