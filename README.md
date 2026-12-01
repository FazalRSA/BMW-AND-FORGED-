# FORGED Wheel Configurator

**See forged wheels on a real BMW before you buy.** Pick a car, a factory colour, a wheel design, a size and a finish,
and the car on screen updates as you choose. Prices show in your own currency.

**Live site:** <https://forged-configurator.vercel.app> · **Admin panel:** `/admin` (staff only)

---

## At a glance

| | |
|---|---|
| **What it is** | An online 3D showroom for forged wheels on BMW cars |
| **Who uses it** | Buyers choosing wheels, dealers showing options, the team managing stock and enquiries |
| **Cars** | 18 BMW models: M2, M3, M4, M5, X1, X3, X5, iX3 and 2 Series variants |
| **Wheels** | 6 forged designs: FORGED FSA001 to FSA004, SIXNINE FF-1 and FF-3 |
| **Markets** | South Africa (ZAR), United Kingdom (GBP), United States (USD), Europe (EUR), United Arab Emirates (AED) |
| **Devices** | Phones, tablets and desktops, in any modern browser. Nothing to install |

---

## How a customer uses it

```mermaid
flowchart LR
    A["1. Welcome<br/>Choose a car<br/>and a region"] --> B["2. Configure<br/>Paint → Wheels →<br/>Size → Finish"]
    B --> C["3. Summary<br/>Pictures of the build<br/>and the price"]
    C --> D["Share a link"]
    C --> E["Download a PDF<br/>spec sheet"]
    C --> F["Send an enquiry"]
    C --> G["Save to garage<br/>(Google sign-in)"]
    E --> H(["The team is emailed<br/>every enquiry"])
    F --> H
```

1. **Welcome.** Swipe through the cars and pick one. Choose your region, and prices switch to that currency.
2. **Configure.** Choose paint, wheel, size and finish. The price for a set of four updates as you go.
3. **Summary.** See studio pictures of your build, then share it, download a PDF, send an enquiry, or save it to your
   garage.

---

## What you see on screen

Every car looks like a studio photograph when it stands still, and turns as a live 3D model when you drag it.

```mermaid
flowchart LR
    R["Car at rest<br/>Studio-quality picture<br/>(pre-rendered in Blender)"] -->|"drag the car"| L["Live 3D model<br/>Turns freely<br/>in the browser"]
    L -->|"tap a view:<br/>Front, Side, Rear,<br/>Wheel, Top"| R
```

- **At rest**, the car is a picture made ahead of time with Blender's photorealistic renderer, recoloured to the
  paint you chose. The wheels on it are pictures too, one for each design, finish and size.
- **When you drag it**, the app swaps in the car's 3D model so you can turn it all the way round.
- **A new rim model** uploaded in the admin panel shows straight away as live 3D, including at rest, until its studio
  pictures are made (see [Updating a rim](#updating-a-rim-with-a-better-3d-model)).

---

## The line-up

| Family | Models |
|---|---|
| **M2 and 2 Series** | M2 CS, M240i |
| **M3** | M3, M3 Touring, M3 CS, M3 CS Touring |
| **M4** | M4 Competition, M4 CS, M4 CSL, M4 Convertible |
| **M5** | M5, M5 Touring |
| **X models** | X1, X3, X3 M50, X5, X5 M Competition, iX3 M60 |

| Wheel | Maker | Note |
|---|---|---|
| FSA001 | FORGED | Staggered set: a wider rear rim |
| FSA002, FSA003, FSA004 | FORGED | |
| FF-1, FF-3 | SIXNINE | |

Each wheel comes in its own sizes and finishes, set in the admin panel.

---

## How it fits together

```mermaid
flowchart TB
    subgraph Visitors
        U["Customer's browser<br/>(phone or desktop)"]
        S["Staff in /admin"]
    end
    subgraph Hosting["Vercel (hosting)"]
        APP["The configurator<br/>React + Three.js"]
    end
    subgraph Data["Supabase (database)"]
        CAT[("Catalogue<br/>cars, paints,<br/>wheels, prices")]
        ACC[("Accounts<br/>and saved builds")]
        LEAD[("Enquiries")]
        FILES[("Uploaded files<br/>rim models, images")]
    end
    MAIL["n8n<br/>sends the emails"]

    U --> APP
    S --> APP
    APP <--> CAT
    APP <--> ACC
    APP --> LEAD
    APP <--> FILES
    LEAD --> MAIL
    MAIL --> TEAM(["Team inbox"])
```

- **The catalogue lives in the database.** Change a price or a wheel in the admin panel and the live site shows it
  on the next page load. No code change is needed.
- **A built-in copy of the catalogue** ships with the app, so it still works if the database is unreachable.
- **Every enquiry is saved and emailed** to the team, with the car, colour, wheel and price.

---

## Everyday tasks

| I want to… | Where | Developer needed? |
|---|---|---|
| Change a price, size, name or finish | `/admin` → **Wheels** | No |
| Hide a car or wheel without deleting it | `/admin` → untick **Visible** | No |
| Upload a better 3D rim | `/admin` → **Wheels** → **Rim 3D model** | No |
| Read and answer enquiries | `/admin` → **Enquiries** | No |
| Manage dealers and sales | `/admin` → **Dealers** / **Sales** | No |
| Add a new car | [`docs/ADD_PREPARED_CAR.md`](docs/ADD_PREPARED_CAR.md) | Yes |
| Add a market or currency | `config/brand.ts` → `regions` | Yes (a small change) |
| Change brand name, logo, colours or wording | `config/brand.ts` | Yes (a small change) |

Admin sign-in and a demo script: [`docs/ADMIN_AND_DEMO.md`](docs/ADMIN_AND_DEMO.md).

---

## Updating a rim with a better 3D model

```mermaid
flowchart LR
    F["Rim file<br/>(CAD from the maker<br/>is best)"] --> A["/admin → Wheels<br/>→ Rim 3D model<br/>→ Save"]
    A --> C["Converted and stored<br/>automatically"]
    C --> V["Shows on every car<br/>as live 3D<br/>straight away"]
    V -.->|"optional, for the<br/>studio look at rest"| P["A developer re-renders<br/>the wheel pictures"]
```

1. **Get the best file you can.** The wheel maker's CAD file (STEP or IGES) gives the most accurate shape. A GLB, STL
   or OBJ also works. A photo alone has no depth, so deep, concave designs come out flat.
2. **Upload it.** `/admin` → **Wheels** → open the wheel → **Rim 3D model** → choose the file → **Save**. A CAD file is
   converted in your browser first. For a staggered set with a different rear rim, also fill **Rear rim 3D model**.
3. **Check it.** Open the wheel on a car. If the spokes face into the car, tick **Flip** and save again.
4. **For the full studio look at rest**, ask a developer to re-render that wheel's pictures. Until then the new rim
   shows as live 3D, and at rest its tyre can sit slightly over the wheel arch.

The full process: [`docs/RIM_3D_PROCESS.md`](docs/RIM_3D_PROCESS.md).

---

## Selling in another market

The app is built to sell anywhere. Everything that changes per market lives in one file, `config/brand.ts`.

```mermaid
flowchart LR
    P["Price stored once<br/>in US dollars"] --> R{"Customer's region"}
    R --> ZA["South Africa<br/>× 18.2 → ZAR"]
    R --> UK["United Kingdom<br/>× 0.79 → GBP"]
    R --> US["United States<br/>× 1 → USD"]
    R --> EU["Europe<br/>× 0.92 → EUR"]
    R --> AE["UAE<br/>× 3.67 → AED"]
```

| To open a new market | Where |
|---|---|
| Add the region, its currency and its exchange rate | `config/brand.ts` → `regions` |
| Add local dealers | `/admin` → **Dealers** |
| Adjust contact details and guarantees wording | `config/brand.ts` |
| Check that the cars on offer are sold there | `/admin` → **Cars** → **Visible** |

Exchange rates are fixed numbers in that file, so update them when rates move.

---

## From a change to the live site

```mermaid
flowchart LR
    E["Make the change<br/>on a branch"] --> PR["Open a<br/>pull request"]
    PR --> CK["Deploy a preview<br/>and check it<br/>on a phone"]
    CK --> M["Merge into main"]
    M --> D["Deploy to Vercel"]
    D --> LIVE(["Live site updated"])
```

**Merging does not publish.** The Vercel project is not linked to this repository, so deploying is a separate step,
done by hand (or by asking Claude Code to "deploy"). Admin panel changes skip all of this: they go live at once.

---

## For developers

| Part | Technology |
|---|---|
| App | React 19, Vite 6, TypeScript |
| 3D | Three.js in the browser, Blender (Cycles) for the pre-rendered pictures |
| Data, accounts, files | Supabase: Postgres, Google sign-in, storage |
| Emails | n8n workflow ([`docs/EMAILS.md`](docs/EMAILS.md)) |
| Hosting | Vercel (project `forged-configurator`) |
| Package manager | bun |

```bash
bun install
bun run dev      # local copy at http://localhost:3000
bun run lint     # type check plus generated-file checks
bun run build    # production build into dist/
```

**Where things live**

```
config/brand.ts            Brand, wording, regions and currencies
data/configuratorData.ts   Built-in copy of the catalogue (the database is the source of truth)
components/journey/        Welcome → Configure → Summary screens
components/admin/          The /admin panel
services/                  3D engine, studio lighting, wheels, paint, pricing
public/models/             Car and rim 3D models, with credits
public/renders/            Pre-rendered car and wheel pictures
scripts/                   Tools to add cars and rims, render pictures, run checks
supabase/migrations/       Database changes, in order
docs/                      Guides (start with docs/MAP.md)
.claude/skills/            Step-by-step playbooks Claude Code uses in this repo
```

**House rules**

- Run `bun run lint` and `bun run build` before pushing.
- A catalogue change made in code goes in a Supabase migration **and** in `data/configuratorData.ts`.
- Tests and scripts must never create real enquiries: each one emails the team.
- Never commit passwords, keys or tokens.
- Every 3D model needs its licence and credit in [`public/models/CREDITS.md`](public/models/CREDITS.md).

**Further reading:** [`docs/MAP.md`](docs/MAP.md) (start here) · [`docs/HANDOVER.md`](docs/HANDOVER.md) (full
handover) · [`docs/ACCOUNTS.md`](docs/ACCOUNTS.md) · [`docs/WHEEL_INVENTORY.md`](docs/WHEEL_INVENTORY.md) ·
[`docs/PHOTOREAL_METHOD.md`](docs/PHOTOREAL_METHOD.md) · [`docs/SKILLS.md`](docs/SKILLS.md)

---

## Known limits

- **One size for all four wheels.** You choose a single size per set. Different front and rear sizes, as many of
  these cars have from the factory, are planned.
- **New rims at rest.** A newly uploaded rim shows as live 3D until its studio pictures are re-rendered.
- **Visual checks run without a graphics card.** Always look at a change on a real phone before it goes live.

---

## Glossary

| Word | Meaning |
|---|---|
| **3D model / GLB** | A file that describes an object's shape so a browser can draw it from any angle |
| **CAD file (STEP, IGES)** | The engineering drawing a wheel is made from. The most accurate source for a 3D rim |
| **Pre-rendered picture** | An image made ahead of time with a photorealistic renderer, so the car looks like a studio photo |
| **Staggered set** | Wider (or larger) wheels at the back than at the front |
| **Supabase** | The online database behind the catalogue, accounts and enquiries |
| **Vercel** | The service that hosts the website |
| **n8n** | The automation tool that sends enquiry emails |
| **Pull request (PR)** | A proposed change, reviewed before it is merged |
| **Migration** | A small script that changes the database in a recorded, repeatable way |

---

## Credits

3D car models and their licences: [`public/models/CREDITS.md`](public/models/CREDITS.md). The BMW cars from
Blendkit are by Zifir3D Fedorov, used with the author's permission.
