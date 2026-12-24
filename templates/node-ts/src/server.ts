import { createServer } from "node:http";
import { env, handle } from "./app.ts";

const port = Number(process.env.PORT ?? 3000);
createServer(handle).listen(port, "0.0.0.0", () => console.log(`listening on ${port} (${env})`));
