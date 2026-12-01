# Caminho de Narciso — história, mapa e organização

> O roteiro detalhado (atos, notas sala por sala, falas e finais) está em [ROTEIRO.md](ROTEIRO.md).

![mapa](mapa.png)

## A história

Ele acorda num hospital sem saber por que está lá, e começa a investigar.
O hospital está vazio. Pela janela da recepção, o céu está vermelho.

Na verdade é um **pesadelo, um purgatório**. O protagonista é um **psicopata
narcisista**: só pensava em si e, quando alguém brilhava mais do que ele, matava.
Ele **sofreu um acidente de carro e morreu**. Agora paga as consequências. No
fim, a cena corta para o corpo dele agonizando, parado numa cama de hospital, e
para o som da máquina parando o coração.

| Ameaça | Quem é | Por que se comporta assim |
|---|---|---|
| **A filha** (antiga "boneca") | A primeira vítima. Ele quebrou a garganta dela numa fúria porque todos a adoravam, e não a ele. | Dentro da luz da lamparina ela congela e muda de pose. No escuro, rasteja até você. Quando você pisca (a menos de 200 px dela os olhos fecham sozinhos, a cada 6–10 s), ela salta para mais perto. Perto dela (140 px) a sanidade cai 5/s; parada dentro da luz, só 10% disso: manter a lamparina acesa é a defesa. Se te alcança, dá 1 de dano, volta para o canto dela e descansa 5 s. Sprite: `Assets/boneca/filha-Sheet.png` (6 quadros de 64×64). |
| **Torre** | Metáfora da brutalidade dele. | Aparece logo no começo e atropela quem estiver no meio da sala: é a primeira morte que ninguém espera. **Dispara uma única vez por save**: depois disso, não volta ao corredor. |
| **Bailarina** | A esposa, morta também porque era adorada. | Para quando você para. Ela se fingiu de morta naquela noite, e não adiantou, porque ele viu. |
| **Ele sabe** | A culpa que o persegue. | Persegue em linha reta e drena sanidade. |
| **Hatman** | Um soldado das guerras napoleônicas que, em 1812, fez o pacto com o Homem do Espelho, perdeu a alma e virou demônio. É o que o protagonista vai se tornar. | Chefe. Fala com amargura e confirma a verdade; não a explica. |
| **O Homem do Espelho** | O demônio primordial do orgulho, que representa o próprio Narciso. Foi ele quem levou a alma do Hatman. **Nunca é vencido.** | Só aparece em reflexos. Elogia o protagonista, reescreve notas e conduz o caminho. Só pode ser recusado. |

## Fluxo do jogo (segue o mapa)

| # | Sala (cena) | Luz | O que tem |
|---|---|---|---|
| 1 | Consultório 1 `Mapas/Hospital/consultorio_1` | clara | **Início.** Cutscene `intro` (ele acorda). |
| 2 | Corredor dos consultórios `corredor_consultorios` | clara | Liga o Consultório 1, o Consultório 2, o Raio-X e a Recepção. |
| 3 | Raio-X `raio_x` | clara | **Nota**: laudo das fraturas (acidente). |
| 4 | Recepção `recepcao` | clara | **Porta com duas trancas** (objetivo final), janela com céu vermelho. |
| 5 | Sala de espera `sala_de_espera` | clara | Cadeiras vazias. |
| 6 | Corredor da torre `corredor_torre` | escura | **Torre**: a primeira morte inesperada. |
| 7 | Depósito `deposito` | escura | **Nota**: recorte de jornal. Pirula. |
| 8 | Ala psiquiátrica `ala_psiquiatrica` | escura | **A filha**, checkpoint, pirula, **puzzle das caixinhas** (3→5→7→9, a dica está no diário) que dá a **chave 1** (`chave_ala`). |
| 9 | Sala de limpeza `sala_de_limpeza` | escura | Fim do trilho da torre. |
| 10 | Corredor de serviço `corredor_servico` | escura | Liga Limpeza, Elétrica e Farmácia. |
| 11 | Farmácia `farmacia` | escura | Pirulas (cura). |
| 12 | Sala elétrica `sala_eletrica` | escura | **Nota** e **teleporte forçado** para o pesadelo. |
| 13 | Corredor da bailarina `Mapas/Pesadelo/corredor_bailarina` | escura | **Bailarina**: atravessar o corredor inteiro sem morrer. Checkpoint e bilhete com a dica. |
| 14 | Fragmento de memória `fragmento_memoria` | roxa | Cutscene `memoria`, nota, **xadrez das bailarinas**. Quem vence o xadrez é levado à sala vermelha. |
| 15 | Sala vermelha `sala_hatman` | vermelha | **Hatman**. Ao vencer: cutscene `verdade`, **chave 2** (`chave_hatman`) e portal de volta à recepção. |
| 16 | Final `Mapas/Final/final` | — | Ele abre as portas para o céu vermelho, e a cena corta para o hospital real: o monitor desacelera até a linha reta. |

## Paranoia (o foco do projeto)

O autoload `Paranoia` (`Content/Sistemas/paranoia.gd`) dispara eventos por
**chance**, e com mais frequência quanto menor a sanidade:

- **Ecos da vida dele:** sirene, ambulância, carro acelerando, a batida.
- **Barulhos baixinhos:** passos, porta, relógio, risada, cachorro.
- **Vultos:** uma silhueta aparece no canto da visão por menos de um segundo e some (some na hora se a luz da lamparina chegar nela). **Para trocar a arte, desenhe a sombra e solte o PNG em `Assets/Vultos/`**: todo PNG da pasta entra no sorteio sozinho. No escuro o jogo clareia o vulto um pouco, para ele virar só um contorno.
- **Efeitos visuais:** a luz da sala pisca, clarão vermelho, frases que piscam na tela.

Para adicionar sons ou frases, edite as listas `SONS` e `FRASES` no topo do
arquivo. Para desligar a paranoia numa cena, coloque a raiz dela no grupo
`sem_paranoia`.

A **trilha** (`musicas/hospital_vazio.ogg`, `sala_vermelha.ogg` e `memoria.ogg`)
foi feita no Chipforge e é baixa de propósito. Para regerar:
`python tools/trilha_chipforge.py`.

## Lamparina, ritmo e cutscenes

- **Lamparina** (no lugar da lanterna): fica no chão, na entrada do corredor da torre. Depois de pega, **acende sozinha em toda sala escura** e ilumina em volta, num raio de 115 px com a chama tremulando. **[F] cobre a chama com a mão** (é o que salva da bailarina). Código: `Content/Player/movimento.gd` (seção LAMPARINA) e `Content/Interativos/lamparina.gd`.
- **Ritmo:** o Narciso anda a 95 px/s. Cada sala pode mudar isso em `CanvasModulate > ritmo_jogador`; no corredor da bailarina é 0.55 (52 px/s).
- **Cutscenes:** o texto é escrito devagar e **só avança com clique, E ou Espaço** (um "▼" pisca quando dá para seguir). O 1º clique completa o texto; o 2º avança.
- **Música:** a trilha das salas para sozinha no menu, no Game Over e no final; cada tela toca só a própria música.

## Configurações e pausa

- **[Esc] no jogo** abre a pausa: Continuar, Opções, Menu principal e Sair (`UI/Opcoes/menu_pausa.gd`).
- **Opções** (no menu principal e na pausa): volume geral, de música e de efeitos;
  tela cheia; resolução (950×540, 1280×720, 1600×900, 1920×1080); VSync. Tudo é
  salvo em `user://configuracoes.cfg` (`Content/Sistemas/configuracoes.gd`).
- Áudio em barramentos (`default_bus_layout.tres`): **Musica** (Trilha e
  cutscenes) e **Efeitos** (todo o resto, aplicado automaticamente).
- O menu principal mostra **CONTINUAR** quando existe um checkpoint salvo.
- A pixel art usa filtro **Nearest** no projeto inteiro (sem borrão).

## Portas e gatilhos (por que não trava mais)

Toda passagem entre salas herda de `Content/Componentes/passagem.gd`:
- Ela só "arma" quando o jogador já está na sala; se ele nasceu em cima dela,
  só depois que sair da área.
- Se a troca de sala for recusada (porque outra já está em andamento), o
  jogador recebe o controle de volta em vez de ficar congelado.

## Testes (rodam sem abrir o editor)

```
Godot_console.exe --headless --path . res://tools/teste_cenas.tscn       # carrega as 18 cenas, pausa e opções
Godot_console.exe --headless --path . res://tools/teste_transicoes.tscn  # vai-e-volta martelado no gatilho
Godot_console.exe --headless --path . res://tools/teste_filha.tscn       # mecânica da filha
Godot_console.exe --headless --path . res://tools/teste_xadrez.tscn      # partida de xadrez completa
Godot_console.exe --headless --path . res://tools/teste_puzzle_ala.tscn  # puzzle das caixinhas com a filha ativa (sanidade)
Godot_console.exe --headless --path . res://tools/teste_torre.tscn       # lamparina, falas e torre (uma vez só)
Godot_console.exe --headless --path . res://tools/teste_cutscene.tscn    # cutscene só avança com clique
Godot_console.exe --headless --path . res://tools/teste_som_ritmo_vultos.tscn  # música no game over, ritmo e vultos
```

## Como trocar a arte

**Tudo é imagem. Redesenhe o arquivo com o mesmo nome e exporte por cima: o jogo
pega a nova textura sozinho.**

| O quê | Onde fica o PNG do jogo | Fonte `.aseprite` |
|---|---|---|
| Placeholders (nota, chave, caixinha, cadeiras, quadro elétrico, carrinho, balde, negatoscópio, papéis, relógio, janela, retrato, portal, chão vermelho) | `Assets/Placeholders/` | `Minhas artes/Caminho de Narciso/placeholders/` |
| Quadros das cutscenes (240×135) | `Assets/Cutscenes/` | `Minhas artes/Caminho de Narciso/placeholders/cutscenes/` |
| Móveis reaproveitados dos seus tilesets (maca, armário, caixas, estante, mesa, balcão, cama, sangue, planta, soro, monitor, pia, poça, pote, porta dupla) | recortes em `Assets/Props/*.tres` | os seus `consultorio1.2.png` e `TileSetH1.png` |

- A **colisão dos móveis se ajusta sozinha** ao novo tamanho da imagem
  (`Content/Componentes/prop.gd`).
- Para mudar o recorte de um móvel do tileset, abra o `.tres` em `Assets/Props/`
  e ajuste a `region`.
- As **cutscenes** ficam em `Content/Cutscenes/*.tres` (`intro`, `memoria` e
  `verdade`). Em cada quadro dá para trocar a imagem, a legenda, a duração, o
  som, o tremor e o clarão.

## Organização das pastas

```
Mapas/
  Hospital/     salas do hospital (o mapa claro e o escuro)
  Pesadelo/     corredor da bailarina, fragmento de memória, sala do Hatman
  Final/        cena final
  Testes/       mapas de teste
Content/
  Componentes/  porta, gatilho de cena, checkpoint, prop, iluminação da sala
  Interativos/  nota, chave, puzzle de sequência (tecla E)
  Cutscenes/    sistema de cutscene por imagens + as cutscenes (.tres)
  Sistemas/     autoloads: Configuracoes, Leitor (notas/avisos), Paranoia, Trilha
  Xadrez/       turnos do xadrez
  Player/, Dialogos/, Fontes/
Assets/         sprites dos inimigos, tilesets, Placeholders/, Props/, Cutscenes/
tools/          trilha_chipforge.py e os testes headless
UI/Opcoes/      painel de opções e menu de pausa
```

## O que ainda é placeholder ou precisa de ajuste no editor

- As posições dos móveis foram calculadas a partir dos tilemaps. Arraste no
  editor o que ficar torto.
- Os sons **carro acelerando**, **batida** e os **bips do monitor** são
  sintetizados (`efeitos_sonoros/placeholders/`). Troque por gravações reais.
