# Flutter Cache Demo Full

Projeto demonstrativo para ensino de:

- latência;
- responsividade;
- cache em memória;
- cache local persistente;
- cache de imagens;
- estados explícitos de tela;
- estratégias Cache-First, Network-First e Stale-While-Revalidate.

## O que este app faz

A tela principal permite:

- ativar ou desativar cache em memória;
- ativar ou desativar cache local persistente;
- ativar ou desativar cache de imagens;
- escolher a estratégia de carregamento;
- carregar produtos da API pública DummyJSON;
- limpar caches;
- abrir um catálogo demonstrativo.

## Arquitetura

- `services/`: acesso remoto
- `cache/`: cache em memória e persistente
- `repositories/`: política de obtenção de dados
- `state/`: estado explícito da tela
- `pages/`: interface do usuário
- `widgets/`: componentes auxiliares

## Como executar

```bash
flutter pub get
flutter run
```

## Dependências principais

- `http`
- `provider`
- `shared_preferences`
- `cached_network_image`

## API usada

- DummyJSON Products API
# flutter_runtime_cache
