import { describe, it, expect, vi } from "vitest";

type Result = { data: unknown[] | null; error: { message: string } | null };
let result: Result;

/** Una consulta de Supabase: cada paso devuelve la misma, y al esperarla da el resultado. */
const query: Record<string, unknown> = {
  then: (ok: (r: Result) => unknown) => Promise.resolve(result).then(ok),
};
for (const step of ["select", "eq", "order", "limit", "returns"]) query[step] = () => query;

vi.mock("@/lib/supabase/server", () => ({ createServiceSupabase: () => ({ from: () => query }) }));
vi.mock("@/actions/admin", () => ({}));

const { default: AdminPage } = await import("@/app/admin/page");

describe("panel de administración", () => {
  it("avisa si no pudo leer la base, en vez de decir que no hay solicitudes", async () => {
    result = { data: null, error: { message: "Invalid API key" } };
    await expect(AdminPage()).rejects.toThrow("Invalid API key");
  });

  it("abre cuando no hay nada pendiente", async () => {
    result = { data: [], error: null };
    await expect(AdminPage()).resolves.toBeTruthy();
  });
});
