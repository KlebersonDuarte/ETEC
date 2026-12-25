# Módulo III · PRM — Programação de Aplicativos Mobile II

Aplicativos Android que conversam com um servidor: as telas enviam e recebem dados de páginas PHP ligadas a um banco de dados.

## Projetos

- **MyApplication8** — cadastro, login, alteração e exclusão de usuário
- **prog1_blob** — cadastro com foto da galeria, reduzida e enviada em Base64 para um campo BLOB, e lista com pesquisa

## Tecnologias

- Java
- Android Studio
- Ion (requisições HTTP)

## Como rodar

Abra a pasta do projeto no Android Studio e use um aparelho ou emulador com Android 8.1 ou superior. As páginas PHP ficam em uma hospedagem externa e não estão neste repositório. Para usar outro servidor, troque o endereço em `HOST`, no `MainActivity` e no `MainActivity2` do MyApplication8 ou na classe `Servidor` do prog1_blob.
