# api-docker-v0

API minimale FastAPI (V0) empaquetée avec Docker pour valider le cycle HTTP, le build d'image et une architecture réseau de labo.

## Architecture

![Architecture AWS Lab V0](/docs/architecturev0.jpg)

## État actuel (V0)

- Stockage **en mémoire vive** (perdu au redémarrage du conteneur).
- Pas de base de données, pas d'authentification.
- Routes exposées :
  - `GET /health` -> `200 OK`, `{"status": "ok"}`
  - `GET /items` -> `200 OK`, liste des éléments en mémoire
  - `POST /items` -> `201 Created`, corps `{"name": "..."}`, retourne l'objet avec son `id`

## Lancement en local (uv)

```bash
uv sync --frozen
uv run uvicorn main:app --reload --port 8000
```
## Build et test Docker
```bash
uv export --format requirements-txt --no-dev --no-emit-project --output-file requirements.txt
docker build -t api-docker-v0 .
docker run --rm -p 8000:8000 api-docker-v0
```


Tests rapides :
```bash
curl -i [http://127.0.0.1:8000/health](http://127.0.0.1:8000/health)
curl -i -X POST [http://127.0.0.1:8000/items](http://127.0.0.1:8000/items) \
  -H "Content-Type: application/json" \
  -d '{"name":"test"}'
curl -i [http://127.0.0.1:8000/items](http://127.0.0.1:8000/items)
```

## Infra & déploiement labo

La configuration Terraform est dans `infra/`.

```bash
export TF_VAR_ssh_allowed_cidr="$(curl -4 -s ifconfig.me)/32"
terraform -chdir=infra init
terraform -chdir=infra apply
```

Pour le build/push ECR et le lancement sur EC2,c'est au stade de commandes manuelles.

## Nettoyage

```bash
terraform -chdir=infra destroy
```
