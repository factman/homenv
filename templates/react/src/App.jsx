import { useState } from "react";

export default function App() {
  const [count, setCount] = useState(0);
  return (
    <main>
      <h1>__PROJECT__</h1>
      <button type="button" onClick={() => setCount(count + 1)}>Count is {count}</button>
    </main>
  );
}
