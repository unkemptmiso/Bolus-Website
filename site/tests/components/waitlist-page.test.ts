import { existsSync, readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

import { describe, expect, it } from "vitest";

const waitlistPagePath = fileURLToPath(
  new URL("../../src/pages/waitlist.astro", import.meta.url),
);
const waitlistContentPath = fileURLToPath(
  new URL("../../src/content/pages/waitlist.md", import.meta.url),
);
const redirectsSource = readFileSync(new URL("../../public/_redirects", import.meta.url), "utf8");
const officialAppStoreUrl =
  "https://apps.apple.com/us/app/bolus-anesthesia-record/id6761444886";

describe("Android waitlist page", () => {
  it("restores the waitlist page and its metadata", () => {
    expect(existsSync(waitlistPagePath)).toBe(true);
    expect(existsSync(waitlistContentPath)).toBe(true);
  });

  it("keeps old waitlist URLs on the restored page", () => {
    expect(redirectsSource).toContain("/waitlist  /waitlist/  301");
    expect(redirectsSource).not.toContain(`/waitlist/  ${officialAppStoreUrl}  301`);
    expect(redirectsSource).toContain("/waitlist/index.html  /waitlist/  301");
  });
});
