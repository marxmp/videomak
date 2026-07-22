# Face swap em vídeo — versão mínima

Troca o rosto de um **vídeo gravado** pelo rosto de uma **foto**, usando o
FaceFusion. Sem login, sem banco de dados, sem pagamento — só um comando.

## O que você precisa

- [Docker](https://www.docker.com/) + Docker Compose instalados.
- Um **vídeo** (ex.: `video.mp4`).
- Uma **foto do rosto** que vai substituir (ex.: `rosto.jpg`).

## Como usar (3 passos)

1. **Coloque os dois arquivos na pasta `entradas/`**:

   ```
   faceswap-video/
   ├── entradas/
   │   ├── video.mp4     <- seu vídeo
   │   └── rosto.jpg     <- a foto do rosto novo
   ```

2. **Rode o script**, passando primeiro o vídeo, depois a foto:

   ```sh
   ./swap.sh video.mp4 rosto.jpg
   ```

3. **Pegue o resultado** em `saidas/resultado-<data>.mp4`.

> Na **primeira** execução, o FaceFusion baixa os modelos (alguns GB) — isso
> demora bem mais. Nas próximas vezes é bem mais rápido, porque os modelos
> ficam guardados.

## Testar rápido (modo de teste)

Antes de rodar o vídeo inteiro (que em CPU pode levar horas), valide a qualidade
processando só os **primeiros quadros**. Use `FRAMES=N`:

```sh
# processa só os primeiros 30 quadros (~1 segundo de vídeo)
FRAMES=30 ./swap.sh video.mp4 rosto.jpg
```

Você olha o `saidas/resultado-<data>.mp4`, confere se o rosto ficou bom, e só
então roda o vídeo completo (sem `FRAMES`).

## Deixar mais rápido

O "enhancer" de rosto melhora o acabamento, mas **dobra o tempo**. Para acelerar
(com um acabamento um pouco mais bruto), desligue-o:

```sh
ENHANCER=off ./swap.sh video.mp4 rosto.jpg
```

Dá para combinar as duas coisas no teste:

```sh
FRAMES=30 ENHANCER=off ./swap.sh video.mp4 rosto.jpg
```

## Quanto tempo demora?

O FaceFusion processa **quadro a quadro** — o rosto ficar parado no vídeo
**não** acelera o processo. O que pesa é: duração × FPS (nº de quadros),
resolução e, principalmente, **CPU vs GPU**.

Referência para um vídeo de **2 minutos** (~3.600 quadros a 30 fps):

| Ambiente               | Estimativa           |
| ---------------------- | -------------------- |
| **CPU** (este setup)   | ~1 a 3 horas ⚠️      |
| **GPU** (ex.: RTX 3060)| ~6 a 20 min          |
| **GPU forte** (RTX 4090)| ~3 a 10 min         |

Em **CPU**, vídeos de 2 minutos são lentos demais na prática — bom para clipes
curtos. Para vídeos longos, o ideal é usar uma **GPU** (trocaria a imagem
`facefusion/facefusion:3.6.1-cpu` pela variante com CUDA no `docker-compose.yml`
e `--execution-providers cuda` no `swap.sh`). Desligar o enhancer
(`ENHANCER=off`) e reduzir a resolução/FPS do vídeo também ajudam.

## O que tem aqui

| Arquivo              | Para que serve                                             |
| -------------------- | ---------------------------------------------------------- |
| `swap.sh`            | O comando que faz a troca de rosto.                        |
| `docker-compose.yml` | Define o contêiner do FaceFusion (imagem oficial).         |
| `entradas/`          | Onde você coloca o vídeo e a foto do rosto.                |
| `saidas/`            | Onde o vídeo com o rosto trocado é gravado.                |
