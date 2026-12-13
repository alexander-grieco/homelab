# NTFY

## Initial Setup

To create a user account (if one doesn't exist), create an admin role:

```bash
docker exec -it app-ntfy ntfy user add --role=admin alex
```

## Create token to integrate with a service

```bash
docker exec app-ntfy ntfy token add --label=[SERVICE] alex
```
