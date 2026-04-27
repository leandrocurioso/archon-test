import { describe, expect, test } from "bun:test";
import { greet } from "../src/greet";

describe("greet", () => {
  test("greets a name", () => {
    expect(greet("Ada")).toBe("Hello, Ada!");
  });

  test("rejects empty name", () => {
    expect(() => greet("")).toThrow("name is required");
  });
});
