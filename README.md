<!-- markdownlint-disable MD033 MD041 -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="design/logo-dark.svg">
  <img src="design/logo.svg" alt="BatteryBar" height="46">
</picture>
<!-- markdownlint-enable MD033 -->

Um app [vleineker](https://vleineker.com). Bateria do mouse Logitech e dos
fones e outros acessórios Bluetooth na barra de menus do macOS, com
ajuste de sensibilidade (DPI) do mouse sem o app da Logitech.

App nativo em Swift/AppKit, sem Dock, para macOS 13 ou superior. Um
arquivo de código, sem dependências, e compila direto com `swiftc`, sem
Xcode.

## Uso

- A barra de menus mostra um ícone para o mouse e um para cada fone ou
  acessório Bluetooth que o macOS lista com bateria, cada um com a
  porcentagem. Em 15% ou menos o número fica vermelho, e um raio
  aparece quando o aparelho está carregando.
- Aparelho sem leitura (dormindo, desligado ou desconectado) some do
  título até voltar.
- Clique para abrir o menu: bateria de cada aparelho, **Sensibilidade**
  (400, 800, 1200, 1600, 2400 e 3200 DPI), "Atualizar agora", "Abrir ao
  iniciar sessão" (desligado por padrão), "um app vleineker" (abre
  vleineker.com) e "Sair".
- Quando sai uma versão nova no GitHub, o menu mostra "Nova versão X
  disponível"; o clique abre a página da release.
- As leituras se atualizam a cada 60 segundos e quando o Mac acorda.

### Sensibilidade e o perfil interno do mouse

O mouse recusa a mudança de DPI enquanto obedece ao perfil gravado na
memória dele. Por isso, escolher um DPI no menu troca o mouse para o modo
controlado pelo computador. Nesse modo ele ignora o perfil interno (DPI,
botões, taxa de resposta). "Usar perfil interno do mouse", no mesmo
submenu, desfaz.

O DPI escolhido fica salvo e é reaplicado a cada atualização se o mouse
tiver voltado ao perfil interno.

## Aparelhos testados

- **Logitech PRO X 2** no receptor Lightspeed (`046d:c54d`).
- **Sony WH-1000XM4** por Bluetooth.
- **AirPods** por Bluetooth (percentual único, como o macOS informa).

Outros mouses Logitech com HID++ 2.0 em receptor USB devem funcionar para
a bateria, mas não foram testados.

Nenhum nome de fone está fixo no código: aparece qualquer acessório que o
macOS liste em `pmset -g accps`, com o nome que o macOS dá a ele. O ícone
sai do nome (AirPods, mouse, teclado; fone para o resto). Outros fones e
acessórios devem funcionar, mas não foram testados.

## Instalar

### Pelo zip (Releases)

1. Baixe `BatteryBar-x.y.zip` na página de
   [Releases](https://github.com/vleineker/battery-bar/releases/latest).
2. Descompacte e mova `BatteryBar.app` para `~/Applications` (ou
   `/Applications`).
3. Abra o app.

O macOS vai avisar que o app não foi verificado: a assinatura é local
(ad-hoc), sem conta de desenvolvedor Apple. O código é aberto e dá para
compilar você mesmo.

- **macOS 15 ou superior**: depois do primeiro clique bloqueado, vá em
  **Ajustes do Sistema > Privacidade e Segurança**, role até o aviso
  sobre o BatteryBar e clique **Abrir Mesmo Assim**. Só precisa uma vez.
- **macOS 13 e 14**: botão direito no app > **Abrir** > **Abrir**.
- **Pelo terminal**, sem passar pelo aviso:

  ```bash
  xattr -d com.apple.quarantine ~/Applications/BatteryBar.app
  ```

O ícone só aparece na barra de menus quando algum aparelho tem leitura
de bateria.

### Pelo código

Precisa do Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/vleineker/battery-bar.git
cd battery-bar
./build.sh
open build/BatteryBar.app
```

Compila localmente um binário universal (Apple Silicon e Intel), com
assinatura local (ad-hoc). Para manter o app, copie
`build/BatteryBar.app` para `~/Applications`.

## Linha de comando

```bash
B=build/BatteryBar.app/Contents/MacOS/BatteryBar
$B --list           # leituras cruas de bateria e DPI
$B --set-dpi 1600   # define o DPI (100 a 6400)
$B --onboard        # devolve o controle ao perfil interno do mouse
```

## Como funciona

- **Mouse:** protocolo HID++ 2.0 da Logitech pelo receptor (vendor
  `046d`, usage page `FF00`), com a API de HID do macOS. Bateria pelo
  recurso `0x1004`, com `0x1000` de reserva. Não pede permissão.
- **Sensibilidade:** recurso `0x2202` para ler e definir o DPI, e recurso
  `0x8100` para alternar entre o perfil interno e o modo controlado pelo
  computador. São as únicas escritas feitas no mouse.
- **Fones e outros acessórios:** uma leitura para cada linha de
  `pmset -g accps` que não seja a bateria do próprio Mac.
- **Versão nova:** uma consulta à última release do repositório no GitHub,
  no máximo a cada 24 horas. É o único uso de rede do app, e falha em
  silêncio quando não há conexão.

## Limitações

- Não foi verificado se o mouse volta sozinho ao perfil interno ao ser
  desligado.
- O mouse às vezes não responde ao receptor por alguns instantes; a
  bateria dele some do título até a próxima leitura.
- Fone e acessório só aparecem enquanto estão conectados ao Mac.
- Mouse por Bluetooth e receptores Unifying ou Bolt não foram testados.

## Créditos

O formato das mensagens veio da documentação do HID++ 2.0 e da pesquisa
do [Solaar](https://github.com/pwr-Solaar/Solaar). A ideia veio do
[Wireless Battery](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor),
que faz o mesmo no Windows. Nenhum código desses projetos foi copiado.

## Contribuir e licença

Como compilar e mandar mudanças: [`CONTRIBUTING.md`](CONTRIBUTING.md).
Código sob a licença MIT ([`LICENSE`](LICENSE)).
