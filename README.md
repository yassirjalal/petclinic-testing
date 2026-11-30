# Spring PetClinic — automated testing campaign

ISEP II.3525 *Tests & Tests Automation* final project.

The system under test is Spring PetClinic, a veterinary clinic application: owners, pets, visits, vets, specialties, pet types and users with roles. It is made of two open-source projects, imported here with their full history.

| Folder | Upstream project | Commit tested | Licence |
|---|---|---|---|
| `api/` | [spring-petclinic/spring-petclinic-rest](https://github.com/spring-petclinic/spring-petclinic-rest) | `3c1dadd3bcc6a1f2280382244d3681e6a23802a1` (2026-11-25) | Apache-2.0 (`api/LICENSE.txt`) |
| `front/` | [spring-petclinic/spring-petclinic-angular](https://github.com/spring-petclinic/spring-petclinic-angular) | `9b5c39c0ec4f04b2ceee40611ccf4a39af46e4fe` (2026-11-26) | MIT in `package.json`, Apache-2.0 in source headers; no licence file |

The tag `baseline` marks the frozen version under test. `api/` and `front/` are left as published upstream; everything added for the campaign lives outside them, apart from the features implemented with TDD.

## Quick start

Requirements: Docker Desktop (or Docker Engine with Compose v2).

```bash
docker compose up --build
```

| Service | URL |
|---|---|
| Front end | http://localhost:4200 |
| REST API | http://localhost:9966/petclinic/api |
| Swagger UI | http://localhost:9966/petclinic/swagger-ui.html |
| Health | http://localhost:9966/petclinic/actuator/health |

The API uses an in-memory H2 database seeded at startup, so every restart begins from the same data. The front end calls the API at `http://localhost:9966`, so that port is fixed. The front-end port can be changed with `FRONT_PORT`.

```bash
./scripts/smoke-test.sh      # checks the running stack
docker compose down          # stops it
```

### Variants

```bash
PETCLINIC_SECURITY_ENABLE=true docker compose up --build                            # basic authentication and roles
docker compose -f docker-compose.yml -f docker-compose.postgres.yml up --build      # PostgreSQL instead of H2
```

With security enabled, the seeded user is `admin` / `admin` with the roles `OWNER_ADMIN`, `VET_ADMIN` and `ADMIN`.

## Existing tests

The upstream projects ship their own tests. They run in CI as a reference but are not part of this campaign's work and are reported separately.

| Location | Kind |
|---|---|
| `api/src/test/` | JUnit 5 controller and service tests (MockMvc, several persistence profiles) |
| `api/src/test/postman/` | Postman non-regression collection |
| `front/src/**/*.spec.ts` | Angular unit tests (Vitest) |
| `front/e2e/` | Playwright end-to-end tests |

## Repository layout

| Path | Content |
|---|---|
| `api/`, `front/` | Upstream projects |
| `infra/docker/` | Dockerfiles and nginx configuration |
| `scripts/` | Utility scripts |
| `.github/workflows/` | CI pipeline |

## Running upstream tests locally

```bash
cd api && ./mvnw verify               # JUnit tests and JaCoCo report in api/target/site/jacoco
cd front && npm ci && npm run test:ci # Angular unit tests
```

## Continuous integration

`.github/workflows/ci.yml` runs on every push, on pull requests, nightly at 02:00 UTC and on manual dispatch:

1. API build and upstream unit tests, with coverage summary
2. Front-end build, lint and upstream unit tests
3. Full stack started with Docker Compose and checked with `scripts/smoke-test.sh`
