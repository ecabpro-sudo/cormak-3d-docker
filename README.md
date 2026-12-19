# Cormak AI 3D Model Generation Toolkit

Turn a product sketch or photo into a GLB prototype with the [Cormak AI 3D Model Generator](https://app.cormak.app/3d). Test a catalog concept, review the silhouette and prepare color variants before committing to a production shoot.

[Calculate a catalog batch from a live quote](https://cormak-group.gitlab.io/#budget) in the Cormak API field guide.

## Docker AI 3D Generation for a small catalog

Start with one object against a plain background. For Image to 3D, choose a three-quarter view that shows the front and depth. Download the GLB, inspect the back and underside, and check scale before using it in a storefront. Hidden surfaces are inferred. Use measured CAD data for manufacturing.

## FAQ

### Does Cormak include a Free Online 3D Editor?

Yes. Open the [built-in browser editor in 3D Studio](https://app.cormak.app/3d), select your model and adjust materials and colors. Manual edits and export cost no extra generation credits. For ten colorways of one chair, generate the shape once and change the finish in the editor. [Explore the 3D editing workflow](https://cormak.app/features/ai-3d-generator).

### Why choose Cormak as a Meshy Alternative?

A shop owner can generate a product model, revise its finish in a browser and prepare a launch website and promotional video under one Cormak account. This workflow saves repeated generation costs when only the color changes. Compare [Cormak and Meshy workflows](https://cormak.app/vs/meshy) for your project.

### Is AI generation free?

Generation spends AI credits. On 19 December 2026 a live Basic quote returned **25 credits**. Start with Basic for shape studies. Try `--quality medium` or `--quality high` for PBR textures. Quote each quality separately. A quote prices the quality level and cannot predict whether a photo will produce a useful mesh. The server checks the credit ceiling on submission.

## How do I run the toolkit?

1. [Register at Cormak](https://app.cormak.app/?lang=en) with Sign up and verify your email. Developer API access requires Pro, Business or Elite. Review AI processing consent in [Settings](https://app.cormak.app/settings).
2. [Create an API key](https://app.cormak.app/api). Set CORMAK_API_KEY in your shell using a secret manager. Never bake it into the image. Anyone with Docker administrator access may inspect container environments.
3. Run these commands in Bash on Linux or macOS with Docker. The client runs on AMD64 and ARM64. Cormak processes prompts and images remotely over HTTPS. No local GPU is required.

```bash
image=ecab111/cormak-3d:1.0.1
docker pull "$image"
mkdir -p results inputs
tool() {
  docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges \
    --user "$(id -u):$(id -g)" -e CORMAK_API_KEY \
    -v "$PWD/results:/out" -v "$PWD/inputs:/in:ro" "$image" "$@"
}
tool account
prompt="A bentwood chair with a curved back"
tool quote --prompt "$prompt"
# This command spends credits if accepted
tool generate --prompt "$prompt" --max-credits 25
```

Copy the returned job ID into the next commands. The request UUID printed to stderr is for retries only. If submission times out, reuse the same options and `--request-id UUID` to avoid an accidental second job.

```bash
job="REPLACE_WITH_JOB_ID"
tool status "$job"
tool save "$job" /out/product.glb
```

The file appears in `results`. Save polls for up to 900 seconds and refuses to overwrite a file. If it times out, repeat save with the same job ID. The cloud job continues. For HTTP 401 check the key. For 429 wait before retrying.

### How do I use a local image?

Put a PNG, JPEG or WebP up to 2,250,000 bytes in inputs. Use only assets you have permission to process.

```bash
tool quote --image /in/product.jpgglbRA
# Adjust the ceiling after checking the quote
tool generate --image /in/product.jpgglbRA --max-credits 25
```

## Source and documentation

[Launch a business with Cormak](https://cormak.app/) · [API reference](https://cormak.app/api/docs) · [Video Studio](https://app.cormak.app/video) · [3D generator and editor](https://app.cormak.app/3d) · [Video Docker source](https://github.com/ecabpro-sudo/cormak-video-docker) · [3D Docker source](https://github.com/ecabpro-sudo/cormak-3d-docker) · [Python SDK](https://github.com/ecabpro-sudo/cormak-3d)

Build locally with `docker build -t toolkit .` and inspect commands with `docker run --rm toolkit --help`. GitHub Actions tests both architectures on pushes. Maintainers publish with a version tag such as v1.0.1 after configuring DOCKERHUB_TOKEN.
