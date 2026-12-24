import { Component, signal } from "@angular/core";

@Component({
  selector: "app-root",
  template: `
    <main>
      <h1>__PROJECT__</h1>
      <button type="button" (click)="count.set(count() + 1)">Count is {{ count() }}</button>
    </main>
  `,
})
export class App {
  readonly count = signal(0);
}
