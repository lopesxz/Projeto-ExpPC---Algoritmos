# 🚀 A Jornada de Mauro

Orientado por docentes do grupo de extensão **ExpPC da UFPel** e desenvolvido na **Godot Engine**, o jogo aborda o ensino básico do conceito de algoritmos por meio da montagem de instruções em blocos. Pensado para crianças do ensino fundamental, "A Jornada de Mauro" estimula o raciocínio lógico e a lógica de programação dos jogadores, que têm como objetivo guiar o Mauro para fora do labirinto em que está preso em cada fase.

Durante as partidas, o jogo salva em um arquivo `.json` por jogada o algoritmo montado, o número de tentativas e o tempo gasto em cada fase. Assim, o professor pode acompanhar a curva de aprendizado de cada aluno e escolher o melhor método de ensino.

---

## 🎮 Como baixar e jogar (Windows)

Não é preciso instalar a Godot nem ter internet para jogar.

1. Acesse a página de **[Releases](https://github.com/lopesxz/Projeto-ExpPC---Algoritmos/releases)** deste repositório.
2. Na versão mais recente, baixe o arquivo `A-Jornada-de-Mauro-Windows.zip`.
3. Clique com o botão direito no `.zip` e escolha **Extrair tudo...**.
4. Abra a pasta extraída e dê dois cliques em `A Jornada de Mauro.exe`.

> **Aviso do Windows:** como o jogo não tem assinatura digital, o Windows pode mostrar a tela "O Windows protegeu o computador". Clique em **Mais informações** e depois em **Executar assim mesmo**.

**Requisitos:** Windows 10 ou 11 (64 bits) e uma placa de vídeo com suporte a OpenGL 3.3 (praticamente qualquer computador dos últimos 10 anos).

---

## 🛠️ Tecnologias e Ferramentas Utilizadas
* **Engine:** Godot 4
* **Linguagem:** GDScript
* **Controle de Versão:** Git & GitHub
* **Assistentes de IA (Gemini 4 Neon e Claude Opus 5.5):** Utilizados como ferramentas colaborativas de apoio ao desenvolvimento, auxílio na estruturação de scripts em GDScript, depuração de lógica e revisão textual da documentação.

---

## 📂 Estrutura do Projeto
```text
res://
├── Cenas/                  # Cenas do jogo (.tscn)
│   ├── Areas/              # Interface de montagem e blocos de comando (comando, repita)
│   ├── Fases/              # Tutorial, fases do jogo e a cena do personagem (Mauro.tscn)
│   └── Menu/               # Menu principal, história, tela de nome, seleção de fases e fonte
├── Scripts/                # Códigos em GDScript (.gd)
│   ├── Mauro.gd            # Movimento e lógica do personagem
│   ├── global_jogo.gd      # Controle global e passagem de fases
│   ├── GerenciadorLog.gd   # Registro das métricas em JSON
│   └── ...                 # Scripts das fases, menus e blocos
├── Imagens/                # Imagens, botões, fundos e tilesheet (.png / .jpg)
├── SFX/                    # Efeitos sonoros (.wav)
├── project.godot           # Configuração do projeto Godot
└── export_presets.cfg      # Predefinições de exportação
```

---

## 🧑‍💻 Para desenvolvedores

### Rodar pelo código-fonte

1. Instale a **[Godot 4.8](https://godotengine.org/download/archive/)** (versão padrão, não a .NET).
2. Baixe este repositório (botão **Code > Download ZIP**, ou `git clone https://github.com/lopesxz/Projeto-ExpPC---Algoritmos.git`).
3. Na Godot, clique em **Importar**, escolha o arquivo `project.godot` e abra o projeto.
4. Aperte **F5** para jogar.

### Gerar o executável (.exe)

1. Na Godot, vá em **Editor > Gerenciar Modelos de Exportação** e baixe os modelos da versão (só precisa fazer uma vez, com internet).
2. Vá em **Projeto > Exportar**, selecione o preset **Windows Desktop** e clique em **Exportar Projeto**.
3. Salve como `A Jornada de Mauro.exe` numa pasta vazia. Se o arquivo `.pck` for gerado junto, ele deve sempre ficar na mesma pasta do `.exe`.
4. Compacte a pasta em `.zip` e publique em **Releases** no GitHub.
