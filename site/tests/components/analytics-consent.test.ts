import { readFileSync } from 'node:fs';
import { runInNewContext } from 'node:vm';
import { describe, expect, it } from 'vitest';

const source = readFileSync(new URL('../../src/components/site/AnalyticsConsent.astro', import.meta.url), 'utf8');
const script = source.match(/<script is:inline>([\s\S]*?)<\/script>/)![1];

function browser(hostname = 'bolusanesthesia.com', savedChoice: string | null = null, storageUnavailable = false) {
  const handlers: Record<string, () => void> = {};
  const tags: any[] = [];
  const events: Record<string, (event: any) => void> = {};
  const cookies: string[] = [];
  let reloaded = false;
  const button = (name: string) => ({ addEventListener: (_: string, fn: () => void) => { handlers[name] = fn; }, focus() {} });
  const accept = button('accept');
  const reject = button('reject');
  const footer = button('open');
  const panel = { hidden: true, querySelector: (selector: string) => selector.includes('accept') ? accept : reject };
  const document = {
    querySelector: () => panel,
    querySelectorAll: (selector: string) => selector.includes('consent-open') ? [footer] : tags,
    createElement: () => ({ dataset: {}, remove() {} }),
    head: { appendChild: (tag: any) => tags.push(tag) },
    addEventListener: (name: string, fn: (event: any) => void) => { events[name] = fn; },
    get cookie() { return '_ga=example; _ga_9222LT5YNR=example; unrelated=value'; },
    set cookie(value: string) { cookies.push(value); },
  };
  const window: any = {
    location: { hostname, href: `https://${hostname}/`, reload: () => { reloaded = true; } },
    localStorage: {
      getItem: () => { if (storageUnavailable) throw Error('blocked'); return savedChoice; },
      setItem: (_: string, value: string) => { if (storageUnavailable) throw Error('blocked'); savedChoice = value; },
    },
  };
  class Link {
    href = 'https://apps.apple.com/us/app/bolus-anesthesia-record/id6761444886';
    closest() { return this; }
  }
  runInNewContext(script, { window, document, Element: Link, URL });
  return { handlers, tags, panel, window, cookies, clickAppStore: () => events.click({ target: new Link() }), reloaded: () => reloaded };
}

describe('consent-gated web analytics', () => {
  it('sends nothing before consent, remembers rejection and reopens from the footer', () => {
    const page = browser();
    expect(page.panel.hidden).toBe(false);
    expect(page.tags).toHaveLength(0);
    page.clickAppStore();
    expect(page.window.dataLayer).toBeUndefined();
    page.handlers.reject();
    expect(page.panel.hidden).toBe(true);
    expect(page.tags).toHaveLength(0);
    page.handlers.open();
    expect(page.panel.hidden).toBe(false);
    expect(browser('bolusanesthesia.com', 'denied').panel.hidden).toBe(true);
  });

  it('loads one tag after acceptance and records App Store interest once per click', () => {
    const page = browser();
    page.handlers.accept();
    page.handlers.open();
    page.handlers.accept();
    expect(page.tags).toHaveLength(1);
    expect(page.tags[0].src).toContain('G-9222LT5YNR');
    page.clickAppStore();
    const commands = page.window.dataLayer.map((command: any) => Array.from(command));
    expect(commands.filter((command: any) => command[0] === 'config')).toHaveLength(1);
    expect(commands.filter((command: any) => command[1] === 'app_store_clicked')).toHaveLength(1);
  });

  it('keeps local development and previews out of GA even after acceptance', () => {
    for (const host of ['127.0.0.1', 'localhost', 'preview.pages.dev']) {
      const page = browser(host);
      page.handlers.accept();
      page.clickAppStore();
      expect(page.tags).toHaveLength(0);
      expect(page.window.dataLayer).toBeUndefined();
    }
  });

  it('revokes consent immediately, clears GA cookies and reloads', () => {
    const page = browser('www.bolusanesthesia.com', 'granted');
    page.handlers.reject();
    page.clickAppStore();
    expect(page.window['ga-disable-G-9222LT5YNR']).toBe(true);
    expect(page.cookies).toHaveLength(4);
    expect(page.cookies.every(cookie => cookie.startsWith('_ga'))).toBe(true);
    expect(page.reloaded()).toBe(true);
    expect(page.window.dataLayer.at(-1)[2].analytics_storage).toBe('denied');
  });

  it('honors the current choice when browser storage is unavailable', () => {
    const page = browser('bolusanesthesia.com', null, true);
    page.handlers.accept();
    page.clickAppStore();
    expect(page.tags).toHaveLength(1);
    expect(page.window.dataLayer.at(-1)[1]).toBe('app_store_clicked');
  });
});
