# Migration Plan: kig.re Jekyll to Astro

**Date:** 2026-03-22
**Author:** Konstantin Gredeskoul + Claude
**Status:** Draft

---

## Current State Summary

| Aspect | Current |
|---|---|
| Generator | Jekyll 4.3.4 with heavy customizations |
| Content format | 25 published posts + 15 drafts, all AsciiDoc (`.adoc`) → converting to Markdown/MDX |
| Pages | 7 static pages (4 `.adoc`, 3 `.html`) |
| Styling | SASS (17 partials) compiled via Gulp 5 |
| JS deps | jQuery, Bootstrap, Prism.js, Honeycomb OTel, NewRelic |
| Custom plugins | 4 Ruby files (lightbox, TOC, link helpers, quiz tags) |
| Analytics | GA4 `G-C18VWPMEKR`, GTM `GTM-T52MFS5` |
| Newsletter | Mailchimp (expensive, ~1 subscriber per 6 months) |
| Comments | Disqus |
| Deploy | Manual bash script, SCP to `kig@kig.re` |
| Build output | 177 MB `_site` (bloated, unoptimized images) |
| Ruby | 3.4.4 |
| Node | 22.18.0 |

### Pain Points Driving Migration

1. Jekyll build is fragile; gem/plugin compatibility breaks constantly
2. Heavy customization makes upgrades dangerous
3. Gulp + Rake + Makefile + bash deploy = too many moving parts
4. No CI/CD, no preview deployments
5. AsciiDoc support in Jekyll is niche and poorly maintained; AsciiDoc adds friction everywhere
6. Stale design, no mobile-first approach, outdated vendor JS
7. Mailchimp cost vs. value is terrible
8. Writing and publishing friction prevents regular posting

---

## Target Architecture

```
kig.re (Astro 5.x)
├── Frontend: Astro + Islands (React for interactive components)
├── Content: Markdown/MDX (native Astro support, zero config)
├── Styling: Tailwind CSS 4 + custom design system
├── Backend: Rails 8 API-only (auth, subscribers, contact form)
├── Database: PostgreSQL 18 (local dev) / managed (prod)
├── Deploy: GitHub Actions → Cloudflare Pages (static) + Fly.io (API)
├── Newsletter: Buttondown (free tier, API-friendly, cross-post support)
├── Comments: Giscus (GitHub Discussions-based, free, no tracking)
└── LLM pipeline: Post-publish fact-checker + SEO keyword generator
```

---

## Phase 0: Foundation & Tooling Setup

**Goal:** Scaffold the Astro project, establish tooling, verify Markdown/MDX rendering.

### 0.1 Initialize Astro Project

```bash
# From repo root
npm create astro@latest astro-site -- --template minimal
cd astro-site
npx astro add react tailwind mdx
```

- Configure `astro.config.mjs` for hybrid mode (SSG + SSR endpoints for API proxy)
- Set up TypeScript (strict mode)
- Add `justfile` for all build/dev/deploy commands
- Add `.nvmrc` (Node 22.x)

### 0.2 Markdown/MDX Support

Astro has **first-class Markdown and MDX support** out of the box:

- `.md` files work with zero configuration via content collections
- `.mdx` files allow embedding React/Astro components directly in posts
- Built-in syntax highlighting via Shiki (replaces Prism.js, better themes)
- Built-in `remarkPlugins` and `rehypePlugins` for extending Markdown
- Useful plugins to add:
  - `remark-gfm` — GitHub Flavored Markdown (tables, strikethrough, task lists)
  - `remark-toc` — auto-generate table of contents
  - `rehype-autolink-headings` — clickable heading anchors
  - `rehype-external-links` — open external links in new tab

**Why MDX over plain Markdown:**
- Embed interactive components: `<LightboxImage src="..." />`, `<CodeDemo />`
- Conditional rendering, loops over data
- Import and reuse content snippets
- Still reads like Markdown — the JSX is additive, not required

### 0.3 Content Schema Definition

```typescript
// src/content/config.ts
const blog = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    date: z.coerce.date(),
    updated: z.coerce.date().optional(),
    description: z.string(),
    category: z.string(),
    tags: z.array(z.string()).default([]),
    draft: z.boolean().default(false),
    author: z.string().default('Konstantin Gredeskoul'),
    image: z.string().optional(),       // hero/og image
    toc: z.boolean().default(true),     // show table of contents
    keywords: z.array(z.string()).optional(), // SEO (can be LLM-generated)
  }),
});
```

### 0.4 Verify Build Pipeline

- [ ] `astro dev` runs cleanly
- [ ] A test `.md` post renders with proper code highlighting (Shiki)
- [ ] A test `.mdx` post with an embedded React component works
- [ ] Tailwind classes work
- [ ] React islands mount (for interactive components)

**Estimated effort:** 1-2 days (simpler now — no custom AsciiDoc integration needed)

---

## Phase 1: Content Migration

**Goal:** Move all existing content into Astro content collections with zero data loss.

### 1.1 AsciiDoc → Markdown Conversion

**Tooling:** Use Pandoc for batch conversion (most reliable for this):

```bash
# Convert all posts
for f in jekyll/v2/_posts/*.adoc; do
  pandoc "$f" -f asciidoc -t gfm -o "$(basename "${f%.adoc}.md")"
done
```

Then write a Node.js script (`scripts/migrate-posts.ts`) that:

1. Reads the converted `.md` files
2. Extracts and normalizes front matter (remap Jekyll fields → new schema)
3. Fixes internal links, image paths, and any Pandoc conversion artifacts
4. Converts custom AsciiDoc constructs to MDX equivalents:
   - AsciiDoc admonitions (`NOTE:`, `TIP:`, `WARNING:`) → MDX `<Callout type="note">` components
   - AsciiDoc source blocks → fenced code blocks (usually already handled by Pandoc)
   - AsciiDoc tables → GFM tables
   - AsciiDoc cross-references → Markdown links
5. Copies to `astro-site/src/content/blog/YYYY/slug.mdx`
6. Generates a migration report (what changed, what needs manual review)

**Manual review pass:** After automated conversion, spot-check each post for:
- Code block language annotations preserved
- Tables render correctly
- Image references resolve
- Admonitions converted properly

### 1.2 Draft Migration

- Convert 15 drafts the same way, output to `src/content/blog/` with `draft: true` front matter
- Drafts are excluded from production builds but visible in dev

### 1.3 Page Migration

Migrate 7 static pages:
- `about.adoc` → `src/pages/about.mdx` (or pure `.astro`)
- `bio.adoc` → `src/pages/bio.mdx`
- `contact.html` → `src/pages/contact.astro`
- `categories.html` → auto-generated from content collections
- `tags.html` → auto-generated from content collections

### 1.4 Asset Migration

- Copy `jekyll/v2/assets/images/` to `astro-site/public/images/`
- Run image optimization pass (`astro:assets` or `sharp` pipeline)
- Target: reduce 83 MB assets to < 20 MB with modern formats (WebP/AVIF)
- Preserve all URLs that have external backlinks (check GA for top landing pages)

### 1.5 Custom Tag Replacement

Map Jekyll custom Liquid tags to Astro/MDX components:

| Jekyll Tag | MDX Replacement |
|---|---|
| `{% lightbox_image %}` | `<LightboxImage />` React component (imported in MDX) |
| `{% link_to %}` | Standard Markdown `[text](url)` or `<Link />` |
| `{% index_off/on %}` | Front matter `noindex: true` |
| `{% render_time %}` | Remove (use build-time perf tooling instead) |
| `{% macro %}` | MDX components (import and use inline) |
| AsciiDoc TOC | `remark-toc` plugin + custom `<TOC />` component |
| AsciiDoc admonitions | `<Callout type="note/warning/tip">` MDX component |

### 1.6 URL Preservation & Redirects

- Jekyll URL pattern: `/category/YYYY/MM/DD/slug-name`
- Must preserve existing URLs for SEO (or set up 301 redirects)
- Generate `_redirects` file or use Astro's redirect config
- Verify with a crawl of the current site's sitemap

**Estimated effort:** 3-4 days

---

## Phase 2: Design & UI

**Goal:** Modern, distinctive, mobile-first design that reflects Konstantin's brand.

### 2.1 Design System

**Typography:**
- Headings: Inter or Satoshi (bold, modern sans-serif)
- Body: Inter or Source Sans 3 (clean readability)
- Code: JetBrains Mono or Fira Code (ligatures)

**Color Palette:**
- Primary: Deep navy/slate (#0f172a) with electric accent (#3b82f6)
- Background: Off-white with subtle gradient
- Dark mode: Full support with system preference detection

**Spacing/Grid:**
- 8px base unit, 4-column mobile → 12-column desktop
- Max content width: 720px (optimal reading), max page width: 1280px

### 2.2 Layout Components

```
src/
├── layouts/
│   ├── BaseLayout.astro       # HTML shell, meta, analytics
│   ├── BlogLayout.astro       # Post layout with TOC sidebar
│   └── PageLayout.astro       # Static pages
├── components/
│   ├── Header.astro           # Nav with dropdown for additional pages
│   ├── Footer.astro           # Minimal footer, social links
│   ├── TOC.astro              # Floating/sticky table of contents
│   ├── ProjectPanel.astro     # Omnipresent project showcase sidebar
│   ├── PostCard.astro         # Blog listing card
│   ├── TagCloud.astro         # Tag/category browser
│   ├── NewsletterForm.astro   # Buttondown subscribe form
│   ├── SearchDialog.tsx       # React island: Cmd+K search
│   ├── VantaBackground.tsx    # React island: Vanta.js animated bg
│   ├── LightboxImage.tsx      # React island: image lightbox
│   └── InstagramFeed.tsx      # React island: IG feed embed
```

### 2.3 Interactive Background

- Use Vanta.js (NET or WAVES effect) behind hero/header sections
- Keep it subtle: low opacity, slow animation, doesn't compete with text
- Disable on `prefers-reduced-motion`
- Lazy-load: only initialize when visible (IntersectionObserver)

### 2.4 Navigation & Pages

**Primary Nav:**
- Home (blog listing)
- About

**Dropdown "More":**
- Current Projects (open source + commercial)
- Open Source Portfolio (similar to reinvent.one/#open-source)
- Short Bio
- Conferences & Slides
- Contact

**Persistent Side Panel (desktop):**
- Top projects with one-line descriptions
- Resume PDF download icon
- Social links (GitHub, LinkedIn, Substack)

### 2.5 Table of Contents

- Desktop: sticky sidebar TOC (right side), highlights current section on scroll
- Mobile: collapsible drawer, toggle button always visible (fixed bottom-right)
- Generated from AsciiDoc heading structure at build time
- Smooth scroll-to-section on click

### 2.6 Post Page Features

- Estimated reading time
- Published/updated dates
- Category badge + tag pills
- Share buttons (LinkedIn, Twitter/X, copy link)
- Previous/Next post navigation
- Related posts (by tag similarity)

### 2.7 Responsive & Performance

- Mobile-first CSS via Tailwind breakpoints
- All images via `<Image />` component (Astro asset pipeline → WebP/AVIF)
- Font subsetting (only Latin glyphs)
- Critical CSS inlined, rest async
- Target: Lighthouse 95+ on all categories

**Estimated effort:** 5-7 days

---

## Phase 3: Backend & Authentication

**Goal:** Minimal Rails 8 API for user registration, newsletter, and contact form.

### 3.1 Rails 8 API Setup

```bash
rails new kig-re-api --api --database=postgresql --skip-test
```

- PostgreSQL 18 (already running locally)
- API-only mode (no views, no asset pipeline)
- Authentication via `rails generate authentication` (Rails 8 built-in)
- JWT tokens for stateless session management

### 3.2 Data Models

```ruby
# User (registered readers)
create_table :users do |t|
  t.string :email, null: false, index: { unique: true }
  t.string :name
  t.string :password_digest
  t.string :confirmation_token
  t.datetime :confirmed_at
  t.boolean :subscribed_to_newsletter, default: true
  t.timestamps
end

# Contact submissions
create_table :contact_messages do |t|
  t.string :name, null: false
  t.string :email, null: false
  t.text :message, null: false
  t.string :status, default: 'pending'
  t.timestamps
end
```

### 3.3 API Endpoints

```
POST   /api/auth/register       # Create account + send confirmation email
POST   /api/auth/login           # Authenticate, return JWT
POST   /api/auth/confirm/:token  # Email confirmation
POST   /api/auth/forgot-password # Password reset flow
DELETE /api/auth/session         # Logout (invalidate token)
POST   /api/contact              # Contact form submission
POST   /api/newsletter/subscribe # Direct subscribe (no account needed)
DELETE /api/newsletter/unsubscribe/:token
```

### 3.4 Email Service

- Use Postmark or Resend (both have generous free tiers)
- Transactional only: confirmation, password reset, contact form notification
- Newsletter bulk sends: delegate to Buttondown API

### 3.5 Deployment

- Fly.io (free tier covers this workload easily)
- Single Fly Machine with attached PostgreSQL
- Environment: `RAILS_ENV=production`, `DATABASE_URL`, `SECRET_KEY_BASE`

**Estimated effort:** 3-4 days

---

## Phase 4: SEO, Analytics & Syndication

**Goal:** Preserve and improve search rankings, automate cross-posting.

### 4.1 SEO Optimization

- Sitemap generation: `@astrojs/sitemap`
- RSS feed: `@astrojs/rss` (preserve `/index.xml` URL)
- robots.txt with sitemap reference
- JSON-LD structured data (Article, Person, BreadcrumbList)
- Open Graph + Twitter Card meta tags on every page
- Canonical URLs on all pages
- Auto-generated meta descriptions (first 160 chars of post, or LLM-generated)

### 4.2 Analytics Preservation

**Critical: preserve continuity of GA4 data.**

- Keep GA4 property `G-C18VWPMEKR`
- Keep GTM container `GTM-T52MFS5`
- Add a GTM "version" event on page load to mark the Astro migration:
  ```javascript
  gtag('event', 'site_version', { version: 'astro-v3', deploy_date: '2026-XX-XX' });
  ```
- Create a GA4 annotation for the deploy date
- Remove NewRelic (unless actively monitored)
- Remove Honeycomb browser OTel (overkill for a blog)
- Keep Datadog only if server-side monitoring is needed for the Rails API

### 4.3 Replace Mailchimp

**Recommended: Buttondown**
- Free for first 100 subscribers
- Markdown/plain text emails
- API for programmatic subscribe/send
- RSS-to-email automation (auto-sends new posts to subscribers)
- Import existing Mailchimp subscribers via CSV export

**Migration steps:**
1. Export Mailchimp subscriber list (CSV)
2. Create Buttondown account, import subscribers
3. Set up RSS-to-email with the Astro RSS feed URL
4. Replace Mailchimp form HTML with Buttondown form
5. Cancel Mailchimp subscription

### 4.4 Replace Disqus Comments

**Recommended: Giscus**
- Based on GitHub Discussions (free, no ads, no tracking)
- Supports reactions, threading
- Visitors comment via GitHub OAuth
- Lightweight JS widget

### 4.5 Cross-Syndication Pipeline

Build a `scripts/syndicate.ts` script (or GitHub Action) that on new post publish:

1. **Substack:** Use Substack API (or their import feature) to cross-post full article
2. **Medium:** Use Medium API (`POST /users/{userId}/posts`) with `canonicalUrl` pointing to kig.re
3. **LinkedIn:** Generate a short summary (via LLM) and post via LinkedIn API with link back

All cross-posts must include `canonicalUrl` or "Originally published at kig.re" to avoid SEO penalties.

### 4.6 LLM-Powered SEO Keywords

- At build time (or via a pre-publish script), pass each post to Claude API
- System prompt: "Generate 5-10 SEO keywords/phrases for this technical blog post"
- Store in front matter `keywords` field
- Inject into `<meta name="keywords">` and JSON-LD

**Estimated effort:** 3-4 days

---

## Phase 5: LLM Fact-Checking Pipeline

**Goal:** Every post is fact-checked before publish.

### 5.1 Fact-Check Script

`scripts/fact-check.ts`:

1. Read the Markdown/MDX source of a post
2. Send to Claude API with system prompt:
   > Your job is to review this blog post for accuracy:
   > 1. Find any factual inaccuracies. Mark them with ~~strikethrough~~ and **bold**.
   > 2. Fact-check all claims using web search, especially against wikipedia.org.
   > 3. For each inaccuracy found, add a `> [!WARNING]` callout block explaining what's wrong.
   > 4. Follow each warning with a `> [!NOTE]` callout explaining the correct information with sources.
   > 5. If the post is accurate, add a single `> [!TIP]` callout at the end: "This post has been fact-checked and no issues were found."
3. Output the annotated Markdown file (or a diff)
4. Author reviews and accepts/rejects suggestions

### 5.2 Integration Points

- **Pre-publish hook:** Run automatically when a post moves from `draft: true` to `draft: false`
- **CLI command:** `just fact-check path/to/post.mdx`
- **GitHub Action:** On PR that modifies a post, run fact-check and post results as PR comment

**Estimated effort:** 1-2 days

---

## Phase 6: Deployment & CI/CD

**Goal:** Zero-friction publish workflow with preview deployments.

### 6.1 Static Site Hosting

**Recommended: Cloudflare Pages**
- Free tier is very generous (unlimited bandwidth)
- Global CDN (faster than self-hosted nginx)
- Preview deployments on every PR
- Custom domain support (kig.re)
- Build command: `cd astro-site && npm run build`

**Alternative: keep nginx on kig.re server**
- If Konstantin prefers to keep the existing server
- Deploy via rsync instead of SCP (incremental, faster)
- Add GitHub Actions workflow to build + rsync on push to `master`

### 6.2 GitHub Actions Workflow

```yaml
# .github/workflows/deploy.yml
name: Deploy
on:
  push:
    branches: [master]

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: 22 }
      - run: npm ci
        working-directory: astro-site
      - run: npm run build
        working-directory: astro-site
      # Option A: Cloudflare Pages
      - uses: cloudflare/wrangler-action@v3
        with:
          command: pages deploy astro-site/dist --project-name=kig-re
      # Option B: rsync to existing server
      # - run: rsync -avz --delete astro-site/dist/ kig@kig.re:/var/www/kig.re/
```

### 6.3 Preview Deployments

- Cloudflare Pages: automatic on every PR (e.g., `pr-42.kig-re.pages.dev`)
- Or: Netlify/Vercel as alternatives with similar PR preview features

### 6.4 DNS Transition

- Current: nginx on kig.re server serves static files
- Target: Cloudflare nameservers → Cloudflare Pages
- Transition plan:
  1. Add Cloudflare as DNS provider
  2. Deploy to Cloudflare Pages, verify at `*.pages.dev` URL
  3. Add custom domain `kig.re` in Cloudflare Pages
  4. Update DNS A/CNAME records to point to Cloudflare
  5. Verify SSL, redirects, and all URLs
  6. Decommission nginx static serving (keep server for Rails API if needed)

**Estimated effort:** 1-2 days

---

## Phase 7: Content & Launch

**Goal:** Launch the new site with fresh content.

### 7.1 Pre-Launch Checklist

- [ ] All 25 posts render correctly with proper formatting
- [ ] All images display, optimized (WebP/AVIF with fallbacks)
- [ ] URLs match old site or 301 redirects are in place
- [ ] GA4 fires correctly, version event tracks
- [ ] RSS feed validates and matches old feed URL
- [ ] Sitemap generates and is submitted to Google Search Console
- [ ] Newsletter form works (Buttondown)
- [ ] Contact form works (Rails API)
- [ ] Comments work (Giscus)
- [ ] TOC works on desktop and mobile
- [ ] Search works (Cmd+K)
- [ ] Lighthouse scores: Performance 95+, Accessibility 100, SEO 100
- [ ] Mobile responsive on iPhone SE through iPad Pro
- [ ] Dark mode toggle works
- [ ] All social meta tags render correctly (use Facebook/Twitter debuggers)
- [ ] 15 drafts are accessible in dev but hidden in production

### 7.2 Launch Sequence

1. Build and deploy to Cloudflare Pages at preview URL
2. Full manual QA pass against checklist
3. Fire GA4 `site_version` event with `astro-v3` tag
4. Switch DNS to Cloudflare Pages
5. Monitor GA4 real-time for 24 hours
6. Submit updated sitemap to Google Search Console
7. Post announcement on LinkedIn, Substack

### 7.3 Post-Launch: Content Velocity

With the new frictionless workflow, target:
- **2-3 posts per week** (as stated in CLAUDE.md goals)
- Write in AsciiDoc → commit → push → auto-deploy + auto-syndicate
- LLM fact-check runs in CI on every post PR

**Estimated effort:** 1-2 days

---

## Execution Timeline

| Phase | Description | Days | Dependencies |
|---|---|---|---|
| 0 | Foundation & Tooling | 1-2 | None |
| 1 | Content Migration (AsciiDoc → MDX) | 3-4 | Phase 0 |
| 2 | Design & UI | 5-7 | Phase 0 |
| 3 | Backend & Auth | 3-4 | None (parallel with 1-2) |
| 4 | SEO, Analytics, Syndication | 3-4 | Phases 1-2 |
| 5 | LLM Fact-Check Pipeline | 1-2 | Phase 1 |
| 6 | Deployment & CI/CD | 1-2 | Phases 1-4 |
| 7 | Content & Launch | 1-2 | All phases |
| **Total** | | **~18-26 days** | |

**Phases 0-2 and Phase 3 can run in parallel**, bringing the critical path down to **~14-20 days**.

Switching to Markdown/MDX saves 1-2 days in Phase 0 alone (no custom AsciiDoc integration) and removes an entire category of future maintenance burden.

---

## Key Decisions to Make

1. ~~**Content format:**~~ **DECIDED — Markdown/MDX.** Native Astro support, zero custom integration, universal syndication compatibility.
2. **Hosting:** Cloudflare Pages (recommended, free CDN) vs. keep self-hosted nginx?
3. **Backend hosting:** Fly.io (recommended) vs. same kig.re server?
4. **Newsletter:** Buttondown (recommended) vs. Resend + custom? vs. ConvertKit?
5. **Comments:** Giscus (recommended) vs. keep Disqus? vs. no comments?
6. **Design:** Should we create mockups/wireframes first, or iterate in code?
7. **Domain for API:** `api.kig.re` subdomain? or `/api` path proxy?

---

## Files & Directories to Keep

```
jekyll/v2/_posts/*.adoc        → convert to .mdx → astro-site/src/content/blog/
jekyll/v2/_drafts/*.adoc       → convert to .mdx → astro-site/src/content/blog/ (draft: true)
jekyll/v2/assets/images/       → optimize and copy to astro-site/public/images/
jekyll/v2/pages/about.adoc     → convert to .mdx → astro-site/src/pages/about.mdx
jekyll/v2/pages/bio.adoc       → convert to .mdx → astro-site/src/pages/bio.mdx
```

## Files & Directories to Retire

```
jekyll/v2/_site/               → replaced by astro-site/dist/
jekyll/v2/_plugins/            → replaced by Astro components/integrations
jekyll/v2/_layouts/            → replaced by astro-site/src/layouts/
jekyll/v2/_includes/           → replaced by astro-site/src/components/
jekyll/v2/_sass/               → replaced by Tailwind CSS
jekyll/v2/gulpfile.js          → no longer needed (Astro handles asset pipeline)
jekyll/v2/Rakefile             → replaced by justfile
jekyll/v2/Gemfile              → only needed if keeping AsciiDoc CLI tools
jekyll/v2/_vendor/             → replaced by npm packages
jekyll/bin/deploy              → replaced by GitHub Actions
```

---

## Revenue Angle

While rebuilding, consider these monetization-friendly additions:

1. **Sponsored posts section** — clearly marked, charge for placement
2. **Digital products page** — sell templates, tools, or guides (Gumroad/Lemon Squeezy integration)
3. **Consulting CTA** — prominent "Hire me" section linking to reinvent.one
4. **Course/workshop landing pages** — for paid technical content
5. **Affiliate links** — for tools and services mentioned in posts (AWS, cloud providers, dev tools)

These can be added incrementally after launch without blocking the migration.
