- The Python sources pass the ty type checker with zero diagnostics: a
  `ty.toml` names the scripts' and eval runners' import roots, and a local
  pre-commit hook runs `uvx ty check`.
