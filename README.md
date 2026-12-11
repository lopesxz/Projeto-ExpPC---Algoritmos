# 🚀 A Jornada de Mauro

Orientado por docentes do grupo de extensão **ExpPC da UFPel** e desenvolvido na **Godot Engine**, o jogo aborda o ensino básico do conceito de algoritmos por meio da montagem de instruções em blocos. Pensado para crianças do ensino fundamental, "A Jornada de Mauro" estimula o raciocínio lógico e a lógica de programação dos jogadores, que têm como objetivo guiar o Mauro para fora do labirinto em que está preso em cada fase.

Durante as partidas, o jogo coleta métricas e as armazena em arquivos `.json`, permitindo avaliar a curva de aprendizado das crianças a partir do algoritmo montado e do tempo gasto em cada tentativa e fase. Dessa forma, o professor pode analisar o desempenho individual de cada aluno e definir o melhor método de ensino com base nessas informações.

---

## 🛠️ Tecnologias e Ferramentas Utilizadas
* **Engine:** Godot 4
* **Linguagem:** GDScript
* **Controle de Versão:** Git & GitHub
* **Assistente de IA (Gemini):** Utilizado como ferramenta colaborativa de apoio ao desenvolvimento, auxílio na estruturação de scripts em GDScript, depuração de lógica e revisão textual da documentação.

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

## 📊 Coleta de Dados
As métricas de cada jogada são salvas em `user://dados_jogada.json`, na pasta de dados do usuário gerada pela Godot para o projeto.
