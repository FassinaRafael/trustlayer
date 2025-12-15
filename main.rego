package trustlayer.authz

# Define que por padrão o acesso é negado
default allow = false

# Regra CORRIGIDA: Permite apenas se o token for igual a 'secret-admin-key'
allow if {
    input.mock_token == "secret-admin-key"
}
