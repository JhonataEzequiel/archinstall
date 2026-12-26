# Tutorial Noctalia + Umbriel

Bem-vindo! São dois programas trabalhando juntos:

- **Umbriel** é o *compositor*: cuida das janelas, dos workspaces, dos layouts e dos atalhos.
- **Noctalia** é o *shell*: barra, lançador de aplicativos, notificações, wallpaper, bloqueio de tela e configurações visuais.

Nos atalhos abaixo, **Super** é a tecla Windows.

---

## 1. Os primeiros cinco minutos

Na primeira vez, o Noctalia pode abrir um assistente de configuração, e o Umbriel mostra a lista de atalhos (qualquer tecla fecha).

| Para... | Atalho |
| --- | --- |
| Abrir o lançador de aplicativos | toque em **Super** sozinho |
| Abrir o terminal | **Super + Enter** |
| Abrir os arquivos | **Super + E** |
| Abrir o navegador | **Super + B** |
| Fechar a janela | **Super + Q** |
| Ver todos os atalhos | **Super + F1** |
| Menu de desligar/reiniciar/sair | **Super + Esc** |

Se esquecer qualquer coisa: **Super + F1**.

## 2. Lidando com janelas

| Para... | Atalho |
| --- | --- |
| Mudar o foco | **Super + setas** (ou H, J, K, L) |
| Mover a janela/coluna | **Super + Shift + setas** |
| Mover com o mouse | **Super + arrastar com o botão esquerdo** |
| Redimensionar com o mouse | **Super + arrastar com o botão direito** |
| Alternar larguras (1/3, 1/2, 2/3) | **Super + R** |
| Ajuste fino de largura | **Super + -** / **Super + =** |
| Ajuste fino de altura | **Super + Ctrl + -** / **Super + Ctrl + =** |
| Tela cheia | **Super + F** |
| Maximizar | **Super + Ctrl + F** (até as bordas: **Super + M**) |
| Janela flutuante (liga/desliga) | **Super + T** |
| Fixar uma flutuante em todos os workspaces | **Super + P** |
| Alternar entre janelas | **Alt + Tab** |

## 3. Workspaces (áreas de trabalho)

Os workspaces são **dinâmicos**: sempre existe um vazio no final. **Para criar um novo, basta ir até o vazio e abrir algo nele.** Quando você sai de um workspace sem janelas, ele desaparece.

| Para... | Atalho |
| --- | --- |
| Ir ao workspace 1–9 | **Super + número** |
| Mandar a janela para o workspace 1–9 | **Super + Shift + número** |
| Próximo / anterior | **Super + Page Down** / **Super + Page Up** |
| Mandar a janela para o próximo / anterior | **Super + Shift + Page Down / Page Up** |
| Visão geral de tudo | **Super + O** |

Na visão geral dá para clicar em uma janela, arrastá-la para outro workspace ou fechá-la.

### Quer workspaces que nunca somem?

Descubra o nome do seu monitor com `umbriel outputs` e acrescente ao final de `~/.config/umbriel/general.toml` (troque `DP-1`):

```toml
[output.DP-1]
workspaces = 5        # sempre 5 workspaces neste monitor
```

## 4. Layouts

O layout define como as janelas dividem o workspace.

| Layout | Como funciona | Atalho |
| --- | --- | --- |
| **Scrolling** (padrão) | Colunas lado a lado numa faixa que rola. Nada encolhe quando você abre mais janelas. | **Super + Alt + 1** |
| **Dwindle** | Cada janela nova divide ao meio o espaço da janela em foco. | **Super + Alt + 2** |
| **Master** | Uma janela principal grande e as outras empilhadas ao lado. | **Super + Alt + 3** |
| **Stacking** | Janelas flutuantes com barra de título, como num desktop tradicional. | **Super + Alt + 4** |

**Super + Y** passa de um layout para o próximo. A troca vale **só para o workspace atual**, então cada workspace pode ter o seu.

### Deixar um layout fixo em cada workspace

A troca por atalho é temporária. Para gravar, edite `~/.config/umbriel/layout.toml`:

```toml
[[workspace]]
index = 2              # segundo workspace
layout.mode = "dwindle"

[[workspace]]
index = 3              # terceiro workspace
layout.mode = "master"
```

Salve o arquivo e pronto. Para mudar o padrão de todos, altere `mode` em `[layout]` no mesmo arquivo.

### Truques de cada layout

- **Scrolling:** **Super + ,** e **Super + .** juntam a janela à coluna vizinha à esquerda/direita (ou a tiram da coluna). **Super + roda do mouse** percorre as janelas.
- **Scrolling (abas):** **Super + W** transforma a coluna em abas; **Super + Alt + ← / →** troca de aba.
- **Dwindle:** **Super + Alt + T** gira a divisão (lado a lado ↔ em cima e embaixo).
- **Master:** **Super + Alt + =** / **Super + Alt + -** aumenta ou diminui o número de janelas principais.

## 5. Wallpaper

1. Coloque suas imagens na pasta `~/Pictures/Wallpapers` (dentro da sua home).
2. Aperte **Super + Shift + W** e clique na imagem.

- Wallpaper aleatório: **Super + Ctrl + W**.
- No lançador, digite `/wall` para procurar um wallpaper pelo nome.
- Para trocar sozinho de tempos em tempos, procure a opção de rotação automática de wallpaper nas configurações (**Super + I**).

## 6. Cores e tema

Abra as configurações com **Super + I**.

- Em **Appearance → Theme** você escolhe uma paleta pronta (Noctalia, Catppuccin, Gruvbox, Nord...) ou cores **geradas a partir do wallpaper**.
- **Super + Ctrl + D** alterna entre tema claro e escuro.
- Para as **bordas das janelas** seguirem o tema, ligue **Umbriel** em **Settings → Templates → Compositors**.

## 7. A barra, o painel de controle e as notificações

- **Super + S** abre o painel de controle (som, rede, Bluetooth, energia, calendário...).
- **Super + N** abre o histórico de notificações.
- Os itens da barra são clicáveis, e você pode reorganizá-los em **Super + I**, na seção da barra.

## 8. O lançador

Toque em **Super** e comece a digitar o nome do programa. Ele também faz mais coisas:

| Digite | O que faz |
| --- | --- |
| uma conta, como `12*7` | calculadora |
| `/` | lista os comandos especiais |
| `/emo` | emojis |
| `/win` | procurar uma janela aberta |
| `/wall` | wallpapers |
| `/session` | bloquear, sair, reiniciar, desligar |

## 9. Capturas de tela e área de transferência

| Para... | Atalho |
| --- | --- |
| Capturar a tela | **Print** |
| Capturar uma região e abrir o editor | **Super + Print** |
| Pegar o código de uma cor | **Super + Shift + C** |
| Histórico da área de transferência | **Super + V** |

No **Super + Print**, selecione a área: o editor abre para você desenhar, escrever ou desfocar antes de salvar ou copiar. As capturas vão para a sua pasta de imagens.

O chaveiro é o **KWallet**. Se ele pedir para criar uma carteira, use a **mesma senha do seu login** para que seja aberta automaticamente. Para gerenciar as senhas, abra o **KWalletManager**.

## 10. Scratchpad: a gaveta escondida

Ótimo para música, chat ou um terminal de apoio.

- **Super + Shift + Espaço**: guarda a janela na gaveta.
- **Super + Espaço**: mostra ou esconde a gaveta.
- **Super + Ctrl + Espaço**: devolve a janela ao workspace.
- **Super + Tab**: alterna entre as janelas da gaveta.

## 11. Bloquear e encerrar

- Bloquear: **Super + Ctrl + L**
- Menu de energia: **Super + Esc**
- Sair direto do Umbriel: **Super + Ctrl + Esc** (pede confirmação)

## 12. Personalizando

| Arquivo em `~/.config/umbriel/` | O que tem nele |
| --- | --- |
| `general.toml` | programas que iniciam junto, variáveis de ambiente, monitores |
| `keybinds.toml` | todos os atalhos |
| `layout.toml` | layout padrão, espaçamento, layout por workspace |
| `appearance.toml` | bordas, cantos arredondados, desfoque |
| `input.toml` | teclado e touchpad |
| `rules.toml` | regras para janelas específicas |

O Umbriel aplica as mudanças quando você salva. Se algo der errado, ele mostra o erro na tela; você também pode rodar `umbriel config validate`.

**Exemplo: novo atalho.** Em `keybinds.toml`:

```toml
"Mod+D" = "spawn discord"
```

Cada atalho só pode aparecer **uma vez** no arquivo.

**Exemplo: ajustar o monitor.** Veja o nome e os modos com `umbriel outputs` e acrescente em `general.toml`:

```toml
[output.DP-1]
mode = "2560x1440@144"
scale = 1.0
```

O Noctalia é configurado principalmente pela interface (**Super + I**).

## 13. Tema em todos os aplicativos

Os modelos de tema já vêm ativados: GTK 3, GTK 4, KColorScheme (Qt e KDE), Ghostty, Kitty, Umbriel, Luciole, btop e Yazi. Basta trocar o tema no Noctalia.

- Alguns aplicativos só atualizam ao serem **fechados e abertos de novo**.
- Flatpaks GTK e KDE já receberam as permissões necessárias.
- Aplicativos com tema próprio (Discord, Steam, navegadores, apps Electron) podem não acompanhar. Veja outros modelos em **Settings → Templates**.

## 14. Aplicativos padrão

| Tipo | Aplicativo |
| --- | --- |
| Arquivos | Luciole |
| Imagens | Gwenview |
| Vídeos / áudio | mpv / VLC (biblioteca de músicas: Elisa) |
| PDF e e-books | Okular |
| Texto | Kate |
| Compactados | Ark |
| Terminal | Ghostty (kitty em hardware sem suporte) |

**LibreOffice** (se instalado) já vem com interface em abas, salva em .docx/.xlsx/.pptx e tem dicionários de português e inglês.

## 15. Se algo der errado

- **A barra sumiu:** abra o terminal (**Super + Enter**) e rode `noctalia`.
- **A rede não aparece:** o Noctalia usa o NetworkManager. Se o seu sistema não usa outro gerenciador de rede, ative com `sudo systemctl enable --now NetworkManager`.
- **Logs:** `~/.cache/umbriel/umbriel.log` e `~/.cache/noctalia/noctalia.log`.
- **Atualizar o sistema:** `yay -Syu`. Umbriel e Noctalia são novos e mudam rápido; vale olhar a documentação depois de atualizações grandes.

Documentação oficial: <https://docs.noctalia.dev/>

Divirta-se testando!
