{ nodejs, writeShellScriptBin }:
writeShellScriptBin "fetchContentDB" ''
  contentdb=false
  modrinth=false

  usage() {
    echo "Usage: fetchContentDB [--contentdb] [--modrinth]"
    echo "With no options, both databases are updated."
  }

  for arg in "$@"; do
    case "$arg" in
      --contentdb)
        contentdb=true
        ;;
      --modrinth)
        modrinth=true
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        echo "Unknown option: $arg" >&2
        usage >&2
        exit 1
        ;;
    esac
  done

  if [ "$contentdb" = false ] && [ "$modrinth" = false ]; then
    contentdb=true
    modrinth=true
  fi

  PIDS=""

  if [ "$contentdb" = true ]; then
    echo "fetching ContentDB..."
    ${nodejs}/bin/node ${./fetchContentDB.js} &
    PIDS="$PIDS $!"
  fi

  if [ "$modrinth" = true ]; then
    echo "fetching Modrinth..."
    ${nodejs}/bin/node ${./fetchModrinth.js} &
    PIDS="$PIDS $!"
  fi

  STATUS=0
  for PID in $PIDS; do
    if ! wait "$PID"; then
      STATUS=1
    fi
  done

  if [ "$STATUS" -ne 0 ]; then
    exit "$STATUS"
  fi
  echo "All selected fetches completed."
''
