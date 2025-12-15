package trustlayer.authz

# Por padrão, nega o acesso (allow = false)
default allow = false

# Regra de teste: Permite acesso se o input tiver uma flag "is_admin" (simulando lógica futura)
allow {
    input.user == "admin"
}