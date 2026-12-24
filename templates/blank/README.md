# __PROJECT__

An open homenv workspace: the compose files, a Node.js container, and no imposed structure.

```bash
homenv up dev                                   # start the container (idles until there is a package.json)
homenv run app npm create vite@latest . -- --template react   # example: scaffold a React app in place
homenv restart dev                              # now it runs your dev script
homenv url                                      # where it is served
```

Things to know:

- The dev server must listen on `0.0.0.0` port `3000`. For Vite-based tools set
  `DEV_COMMAND: npm run dev -- --host 0.0.0.0 --port 3000` under `config: dev:` in `homenv.yaml`. Vite also needs
  `server.allowedHosts: [".localhost"]` in its config if you use the domain name instead of the port.
- A different port, or more services: edit `routes` in `homenv.yaml` and the compose files, then `homenv validate`.
- Not a Node project? Change the base image in `Dockerfile` and the command in `compose.dev.yaml`.
- `prod` builds from the `main` branch and runs `npm start`: adjust the `prod` stage in `Dockerfile` to suit.
