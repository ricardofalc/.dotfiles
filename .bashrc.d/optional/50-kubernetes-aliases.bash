# Optional Kubernetes workflow helpers.
if declare -F kubeconfig_select >/dev/null 2>&1; then
  alias ks='kubeconfig_select'
  alias kns='kube_namespace_select'
  alias 'kns-'='kube_namespace_clear'
fi
