# Administração Linux — Automação de infraestrutura

Repositório de exercícios de Shell Script para administração de usuários, grupos, permissões e provisionamento de um servidor web Apache em Ubuntu/Debian.

## Scripts

### `iac1.sh` — usuários, grupos e diretórios

Cria, de forma idempotente:

- Diretórios `/publico`, `/adm`, `/ven` e `/sec`.
- Grupos `GRP_ADM`, `GRP_VEN` e `GRP_SEC`.
- Usuários de exemplo associados aos respectivos grupos.
- Permissões e propriedade dos diretórios.

| Diretório | Grupo | Permissão | Finalidade |
|---|---|---:|---|
| `/publico` | `root` | `1777` | Escrita compartilhada com sticky bit |
| `/adm` | `GRP_ADM` | `2770` | Acesso restrito ao grupo |
| `/ven` | `GRP_VEN` | `2770` | Acesso restrito ao grupo |
| `/sec` | `GRP_SEC` | `2770` | Acesso restrito ao grupo |

O bit setgid (`2`) nos diretórios de grupo faz com que novos arquivos e subdiretórios herdem o grupo. O sticky bit em `/publico` evita que usuários removam arquivos de outros usuários, apesar da escrita compartilhada.

Os usuários são criados sem senha inicial compartilhada. Defina credenciais individuais por um canal seguro após a execução, conforme a política do ambiente.

### `iac2` — provisionamento do Apache

Atualiza os índices de pacotes, instala Apache, Unzip e certificados CA, baixa o site de exemplo, valida a integridade estrutural do ZIP, publica os arquivos em `/var/www/html` e habilita/inicia o serviço Apache.

O script usa HTTPS e valida o arquivo ZIP, mas não verifica uma soma criptográfica publicada pelo projeto de origem. Para ambientes de produção, fixe uma versão/release e valide um checksum confiável.

## Requisitos

- Ubuntu ou Debian com `apt-get`.
- Bash.
- Privilégios de root ou execução com `sudo`.
- Conexão com a internet para instalar pacotes e baixar o site no segundo script.
- `systemd` para iniciar/habilitar o Apache no segundo script.

## Como executar

Clone o repositório e entre no diretório:

```bash
git clone https://github.com/iamdatagabs/codigo1-linux.git
cd codigo1-linux
```

Revise o conteúdo dos scripts antes de executá-los. Em uma máquina de laboratório:

```bash
chmod +x iac1.sh iac2
sudo ./iac1.sh
sudo ./iac2
```

O primeiro script pode ser executado novamente para reconciliar grupos, usuários, diretórios e permissões. Ele não redefine senhas de usuários já existentes.

## Verificações

Valide a sintaxe antes da execução:

```bash
bash -n iac1.sh
bash -n iac2
```

Depois de executar o primeiro script:

```bash
getent group GRP_ADM
getent group GRP_VEN
getent group GRP_SEC
id carlos
stat -c '%A %U:%G %n' /publico /adm /ven /sec
```

Depois de executar o segundo:

```bash
systemctl status apache2
curl -I http://localhost
```

## Segurança e limitações

- Execute primeiro em VM ou ambiente descartável; os scripts alteram contas, permissões e pacotes do sistema.
- Não há senha padrão embutida nos scripts.
- `/publico` usa `1777`, não `777`, para proteger arquivos entre usuários.
- O segundo script copia os arquivos do site para o document root sem apagar arquivos preexistentes que não estejam no pacote.
- O conteúdo remoto da branch `main` pode mudar. Em produção, prefira uma release ou commit fixado e checksum verificado.
- A instalação de atualizações do sistema pode exigir reinicialização posterior, conforme os pacotes atualizados.

## Portfólio

Consulte também os projetos de engenharia de software e dados no [portfólio](https://iamdatagabs.github.io/iamdatagabs/portfolio/).
