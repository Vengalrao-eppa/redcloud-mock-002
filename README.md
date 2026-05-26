# RedCloud MOCK-002 - Hello World Microservice

This is a small containerised hello-world microservice created for the MOCK-002 assessment.

The solution uses a simple application container behind an Nginx reverse proxy. Nginx owns the public interface, TLS configuration, HTTP-to-HTTPS behaviour, and routing. The application container is only reachable inside the Docker network.

## Why this approach

The service technology stack is still undecided, so the implementation keeps the application intentionally small and focuses on the delivery pattern: containerisation, reverse proxy, HTTPS, routing, validation, and documentation.

This gives developers a working version-zero service and a clean structure that can later be extended into ECS/Fargate, EKS, or another runtime without changing the external API contract.

## Project structure

```text
.
├── app/
│   ├── Dockerfile
│   ├── app.py
│   └── requirements.txt
├── proxy/
│   ├── Dockerfile
│   └── nginx.conf
├── certs/
│   ├── localhost.crt
│   └── localhost.key
├── scripts/
│   ├── generate-certs.sh
│   └── validate.sh
├── docker-compose.yml
├── README.md
└── .gitignore
```

## Run locally

```bash
docker compose up --build
```

The service will be available on:

```text
https://localhost/api/v1
https://localhost/healthcheck
```

The certificate is self-signed for local development, so `curl` commands use `-k`.

## Validate acceptance criteria

In another terminal:

```bash
./scripts/validate.sh
```

The validation checks:

- `https://localhost/api/v1` returns `200`
- `https://localhost/healthcheck` returns `200`
- an unknown path returns `404`
- plain HTTP is redirected/blocked `301`

## Manual checks

```bash
curl -k -i https://localhost/api/v1
curl -k -i https://localhost/healthcheck
curl -k -i https://localhost/unauthorized
curl -i http://localhost/api/v1
```

## Expected behaviour

| Request | Expected response            |
|---|------------------------------|
| `https://localhost/api/v1` | `200 hello world`            |
| `https://localhost/healthcheck` | `200 healthy`                |
| `https://localhost/anything-else` | `404 not found`              |
| `http://localhost/api/v1` | `301 pass` redirect to HTTPS` |

## Design notes

- The app container exposes port `5000` only inside the Docker network.
- Only the reverse proxy publishes ports `80` and `443` to the host.
- TLS certificates are mounted read-only into the proxy container.
- HTTP traffic is promoted to HTTPS using a redirect.
- The validation script provides a repeatable way to check the acceptance criteria and could later be used in CI.

## Future production considerations

For a production AWS deployment, I would likely run this pattern on ECS/Fargate behind an internet-facing Application Load Balancer. TLS could be terminated at the ALB using ACM, or kept under direct service control depending on certificate ownership requirements. Secrets and certificates would be handled through a managed secret store rather than committed to the repository.

If the service later needs a database, I would add environment-specific configuration, secret management, health checks that validate downstream dependencies carefully, and observability for request rate, error rate, latency, and dependency health.
