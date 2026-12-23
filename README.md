# api-docker-v0

API minimale FastAPI (V0) empaquetée avec Docker et déployée automatiquement sur AWS (`eu-north-1`) via Terraform, GitHub Actions (OIDC), Amazon ECR et AWS SSM.

## Architecture

![Architecture AWS Lab V0](docs/architectureV0.jpg)

- **Réseau** : VPC (`10.0.0.0/16`), subnet public (`10.0.1.0/24`), subnet privé (`10.0.2.0/24`), Internet Gateway, Security Group (port `8000` ouvert pour l'API, port `22` restreint à l'IP personnelle).
- **Compute** : Instance EC2 `t3.micro` (Ubuntu 24.04) avec Docker et un profil IAM (`AmazonEC2ContainerRegistryReadOnly` + `AmazonSSMManagedInstanceCore`).
- **Registre** : Amazon ECR (`api-docker-v0`).
- **Sécurité CI/CD** : Authentification GitHub Actions sans clé statique via **OIDC** (`sts:AssumeRoleWithWebIdentity`) et déploiement sans SSH entrant via **AWS SSM `SendCommand`**.

## État actuel (V0)

- Stockage **en mémoire vive** (perdu au redémarrage du conteneur).
- Pas de base de données, pas d'authentification applicative.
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
curl -i http://127.0.0.1:8000/health
curl -i -X POST http://127.0.0.1:8000/items \
  -H "Content-Type: application/json" \
  -d '{"name":"test"}'
curl -i http://127.0.0.1:8000/items
```

## CI/CD (GitHub Actions)

Le pipeline (`.github/workflows/ci-ecr.yml`) se déclenche sur push vers `main` :

1. **CI (`build-and-push`)** :
   - Authentification AWS via OIDC (rôle `github-actions-api-docker-v0-ecr`).
   - Installation de `uv` (`astral-sh/setup-uv`) et export de `requirements.txt`.
   - Build de l'image Docker et push vers Amazon ECR (`api-docker-v0:latest`).
2. **CD (`deploy`)** :
   - Récupération de l'ID de l'instance `api-v0-lab-ec2` (`running`).
   - Exécution à distance via **AWS SSM `SendCommand`** (`AWS-RunShellScript`) : login ECR, `docker pull`, remplacement du conteneur `api-v0` sur le port `8000`, puis check local sur `/health`.

Vérification en ligne :
```bash
curl -i -sS http://<EC2_PUBLIC_IP>:8000/health
```

## Infra & déploiement Terraform

L'infrastructure est découpée en deux modules (actuellement avec des states locaux séparés) :

- **`infra/bootstrap/`** : dépôt ECR `api-docker-v0`, provider OIDC GitHub, rôle IAM `github-actions-api-docker-v0-ecr` et politiques ECR / SSM / `ec2:DescribeInstances`.
- **`infra/`** : VPC, subnets, Internet Gateway, Security Group, EC2 `t3.micro`, profil IAM d'instance (`api-v0-ec2-profile`).

```bash
# 1. Bootstrap (OIDC, IAM CI/CD, ECR)
terraform -chdir=infra/bootstrap init
terraform -chdir=infra/bootstrap apply -var="github_repo=MerwaneBouri/api-docker-v0"

# 2. Infra applicative (VPC, EC2)
export TF_VAR_ssh_allowed_cidr="$(curl -4 -s ifconfig.me)/32"
terraform -chdir=infra init
terraform -chdir=infra apply
```

> Les fichiers `*tfplan*` et `*.tfstate*` ne sont pas versionnés dans Git.

## Nettoyage

```bash
terraform -chdir=infra destroy
terraform -chdir=infra/bootstrap destroy -var="github_repo=MerwaneBouri/api-docker-v0"
```

## Prochaines étapes (Backlog)

- [ ] Migrer les states Terraform locaux vers un **backend S3** chiffré avec verrouillage (`use_lockfile = true`) et unifier les références entre `infra/bootstrap` et `infra/`.
- [ ] Ajouter des filtres `paths` dans `.github/workflows/ci-ecr.yml` pour éviter de rebuild/redéployer sur des changements de doc ou d'infra.
- [ ] Tagger les images avec `${{ github.sha }}` (en plus de `latest`) et ajouter une *lifecycle policy* ECR.