import { Injectable } from "@nestjs/common";

@Injectable()
export class AppService {
  readonly env: string = process.env.APP_ENV ?? "dev";

  info() {
    return { service: "__PROJECT__", env: this.env };
  }
}
