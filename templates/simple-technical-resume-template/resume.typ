// Simple Technical Resume
// Adapted from https://github.com/steadyfall/simple-technical-resume-template
// (MIT, Himank Dave) for the APIMyResume render pipeline.
//
// This template expects data from sys.inputs.resume in JSON format. Unlike the
// upstream package it does NOT use the `datify`/`datetime` machinery: APIMyResume
// passes pre-formatted date strings (Typst cannot parse dates from sys.inputs),
// so `period` is rendered verbatim.

#let ctx = json(bytes(sys.inputs.resume))
#let profile = ctx.header.data

// ===== Profile =====
#let name = profile.at("name", default: "")
#let location = profile.at("location", default: "")
#let email = profile.at("email", default: "")
#let phone = profile.at("phone", default: "")
#let links = profile.at("links", default: (:))
#let github = links.at("github", default: "")
#let linkedin = links.at("linkedin", default: "")
#let website = links.at("portfolio", default: "")

// ===== Document setup =====
#set document(author: name, title: "Résumé | " + name)

#set text(
  font: "New Computer Modern",
  size: 11pt,
  // Disable ligatures so ATS parsers do not get confused.
  ligatures: false,
  // Wrap whole words to the next line instead of breaking them with hyphens.
  hyphenate: false,
)

#set page(
  paper: "a4",
  // Slightly wider side margins than the upstream 0.4in for a little breathing
  // room around the text; top/bottom stay tight so the page still fits densely.
  margin: (top: 0.3in, bottom: 0.3in, left: 0.5in, right: 0.5in),
)

#show link: underline

// Small-caps, ruled section titles (the upstream's signature look).
// `above` tightens the gap between the previous section and this heading
// (default block spacing is ~1.2em); `below` tightens the gap to its content.
#show heading.where(level: 1): it => block(width: 100%, breakable: false, above: 0.5em, below: 0.65em)[
  #set text(size: 12.5pt, weight: "regular")
  #smallcaps(it.body)
  #v(-0.85em)
  #line(length: 100%, stroke: 0.4pt)
  #v(-0.25em)
]

// ===== Components =====

// Render a plain data string with lightweight **bold** support: text between
// paired ** markers is emphasised, everything else is emitted verbatim. Only
// bold is interpreted (no other markup is evaluated), so arbitrary user text
// stays safe and predictable.
#let md(s) = {
  let parts = s.split("**")
  for (i, part) in parts.enumerate() {
    if calc.rem(i, 2) == 1 { strong(part) } else { part }
  }
}

// Normalise a URL for linking. Both forms are accepted everywhere a link is
// rendered — a bare host ("resume.agok.dev/resume/abc") or a complete URL
// ("https://resume.agok.dev/resume/abc") — so a scheme the author already typed
// is never prefixed twice.
#let href(url) = if url.starts-with("http") { url } else { "https://" + url }

// Strip the scheme for display so "https://x.dev/a" and "x.dev/a" read the same
// on the page; the link target itself always keeps the full URL.
#let display-url(url) = {
  if url.starts-with("https://") { url.slice(8) }
  else if url.starts-with("http://") { url.slice(7) }
  else { url }
}

// Wrap `body` in a link to `url` when there is one; return it untouched otherwise.
#let linked(body, url) = {
  if url == "" { body } else { link(href(url))[#body] }
}

// A small "opens elsewhere" mark: a square frame with an arrow escaping its
// top-right corner. Drawn from primitives so the template needs no icon font
// (none is shipped) and the mark scales with the surrounding text size.
#let link-icon(size: 0.62em, thickness: 0.5pt, color: rgb("#333333")) = {
  let s = size
  let sk = thickness + color
  box(baseline: 0.04em, width: s, height: s, {
    place(dx: 0pt, dy: 0.34 * s, rect(width: 0.66 * s, height: 0.66 * s, stroke: sk))
    // Shaft out of the frame, then the two barbs that form the arrow head.
    place(line(start: (0.42 * s, 0.58 * s), end: (0.96 * s, 0.04 * s), stroke: sk))
    place(line(start: (0.60 * s, 0.04 * s), end: (0.96 * s, 0.04 * s), stroke: sk))
    place(line(start: (0.96 * s, 0.04 * s), end: (0.96 * s, 0.40 * s), stroke: sk))
  })
}

// Two rows × two columns: left column left-aligned, right column right-aligned.
#let two-by-two(cols, r1c1, r1c2, r2c1, r2c2) = {
  grid(
    columns: cols,
    align(left)[#r1c1 \ #r2c1],
    align(right)[#r1c2 \ #r2c2],
  )
}

// One row, two columns: left column left-aligned, right column right-aligned.
#let one-by-two(l, r) = {
  grid(columns: (1fr, auto), align(left)[#l], align(right)[#r])
}

// A bold title that links to `url` when there is one, followed by the same
// "opens elsewhere" mark the projects and certifications use. The local rule
// cancels the global link underline so the title reads like the others.
#let linked-title(title, url) = {
  show underline: it => it.body
  [#linked(strong(title), url)#if url != "" [#h(0.3em)#linked(link-icon(), url)]]
}

#let work-entry(title, company, location, period, url: "") = {
  two-by-two((1fr, auto), linked-title(title, url), strong(period), company, emph(location))
  v(-0.3em)
}

// A progression at one company (`roles`): the company anchors the block with
// its location opposite, and each role hangs beneath it carrying its own period
// and bullets. The company is named once, so a promotion reads as one job.
#let company-entry(company, location) = {
  one-by-two(strong(company), emph(location))
  v(-0.3em)
}

#let role-entry(role, period, url: "") = {
  one-by-two(linked-title(role, url), strong(period))
  v(-0.3em)
}

#let edu-entry(institution, location, degree, period) = {
  two-by-two((1fr, auto), strong(institution), strong(location), emph(degree), period)
  v(-0.3em)
}

#let project-entry(name, url, role, period) = {
  // The name links to the project and the mark after it repeats the link, so the
  // entry reads as clickable without an underline: the local rule cancels the
  // global `show link: underline` for both, matching the certifications list.
  let nm = {
    show underline: it => it.body
    [#linked(strong(name), url)#if url != "" [#h(0.3em)#linked(link-icon(), url)]]
  }
  // Name (left) and period (right) on the first line; the role drops to its own
  // line below so a long project/thesis title doesn't collide with it.
  grid(columns: (1fr, auto), align(left)[#nm], align(right)[#period])
  if role != "" {
    v(-0.5em)
    emph(role)
  }
  v(-0.3em)
}

// ===== Header =====
#align(center)[
  #upper(text(size: 23pt, weight: "extrabold")[#name])
]
#v(-1.3em)

#let contact-item(value, link-type: "") = {
  if value != "" {
    if link-type == "https://" {
      // Web links go through href so a value typed with its scheme still works.
      link(href(value))[#display-url(value)]
    } else if link-type != "" {
      link(link-type + value)[#value]
    } else {
      value
    }
  }
}

#align(center, text(size: 9.5pt)[
  #(
    (
      contact-item(phone),
      contact-item(location),
      contact-item(email, link-type: "mailto:"),
      contact-item(website, link-type: "https://"),
      contact-item(linkedin, link-type: "https://"),
      contact-item(github, link-type: "https://"),
    )
      .filter(x => x != none)
      .join("  |  ")
  )
])

#v(0.3em)
#set par(justify: true)
#set list(indent: 0.6em, spacing: 0.65em)

// ===== Sections =====

// Custom (free-form) sections: any title with bullets under it. Each carries an
// optional `after` key naming the built-in section it should follow; "top"
// renders before everything and a missing/"end" key renders at the bottom.
#let all-customs = if "custom" in ctx { ctx.custom.data } else { () }
// One detail block: bold title + inline subtitle, right-aligned period,
// clickable link, bullets.
#let render-custom-detail(title, sub, period, url, bls) = [
  #if title != "" or sub != "" or period != "" [
    #if title != "" [*#title*#if sub != "" [ — #emph(sub)]] else if sub != "" [#emph(sub)]#if period != "" [#h(1fr) #period]#linebreak()
  ]
  #if url != "" [
    // Render the complete URL verbatim and make it clickable.
    #link(href(url))[#url] #linebreak()
  ]
  #for b in bls [
    - #md(b)
  ]
]
#let render-custom(c) = [
  // A little extra air before a Hobbies section so it doesn't crowd the
  // section above it.
  #if lower(c.at("title", default: "")).contains("hobbies") [#v(4pt)]
  = #c.at("title", default: "")
  #let entries = c.at("entries", default: ())
  #if entries.len() > 0 [
    // Multi-entry section: each entry gets its own title/subtitle/period/link/bullets.
    #for e in entries [
      #render-custom-detail(e.at("title", default: ""), e.at("subtitle", default: ""), e.at("period", default: ""), e.at("link", default: ""), e.at("bullets", default: ()))
      #v(1pt)
    ]
  ] else [
    // Legacy single-entry section: detail lives at the section level.
    #render-custom-detail("", c.at("subtitle", default: ""), "", c.at("link", default: ""), c.at("bullets", default: ()))
  ]
  #v(3pt)
]
// Custom sections with an explicit `after` anchor render right after that
// section ("top", a section id, or "end").
#let customs-after(key) = {
  for c in all-customs {
    if ("after" in c) and (c.after == key) {
      render-custom(c)
    }
  }
}
// Custom sections with no `after` key render at the "custom" slot, i.e. wherever
// the custom block sits in the (block-order-derived) layout order.
#let customs-unanchored() = {
  for c in all-customs {
    if "after" not in c {
      render-custom(c)
    }
  }
}

// Per-section renderers. The dispatch loop below decides order from
// ctx.__layout.order, so the section sequence is fully data-driven.
#let render-education() = [
  = #ctx.education.label
  #for ed in ctx.education.data [
    #edu-entry(
      ed.at("institution", default: ""),
      ed.at("location", default: ""),
      {
        let d = ed.at("degree", default: "")
        let f = ed.at("field", default: "")
        if f != "" { d + ", " + f } else { d }
      },
      ed.at("period", default: ""),
    )
    #if ed.at("gpa", default: "") != "" [
      - GPA: #ed.gpa
    ]
    #if ed.at("honors", default: "") != "" [
      - #ed.honors
    ]
    #if ed.at("thesis", default: "") != "" [
      - Thesis: #ed.thesis
    ]
    #for b in ed.at("bullets", default: ()) [
      - #md(b)
    ]
    #v(3pt)
  ]
  // A little extra breathing room after the education section.
  #v(3pt)
]

#let render-experience() = [
  = #ctx.experience.label
  #for job in ctx.experience.data [
    #let roles = job.at("roles", default: ())
    #if roles.len() > 0 [
      // Progression entry: the company header owns the block; the entry's own
      // role/period/bullets are not rendered because the roles carry them.
      #company-entry(job.at("company", default: ""), job.at("location", default: ""))
      #for r in roles [
        #pad(left: 0.6em)[
          #role-entry(r.at("role", default: ""), r.at("period", default: ""), url: r.at("url", default: ""))
          #for b in r.at("bullets", default: ()) [
            - #md(b)
          ]
        ]
        // Roles inside one company sit tighter than separate jobs do, so the
        // progression reads as one block rather than several entries.
        #v(-2pt)
      ]
    ] else [
      #work-entry(
        job.at("role", default: ""),
        job.at("company", default: ""),
        job.at("location", default: ""),
        job.at("period", default: ""),
        url: job.at("url", default: ""),
      )
      #for b in job.at("bullets", default: ()) [
        - #md(b)
      ]
      #v(3pt)
    ]
  ]
  // A progression's roles end with a negative gap, so close the section with
  // a little air before the next heading, as the other sections do.
  #v(6pt)
]

#let render-projects() = [
  = #ctx.projects.label
  #for p in ctx.projects.data [
    #project-entry(
      p.at("name", default: ""),
      p.at("url", default: ""),
      p.at("role", default: ""),
      p.at("period", default: ""),
    )
    #if p.at("description", default: "") != "" [
      #md(p.description)
    ]
    #for b in p.at("bullets", default: ()) [
      - #md(b)
    ]
    #v(3pt)
  ]
]

#let render-skills() = [
  = #ctx.skills.label
  // The categories are `\`-separated lines of one paragraph, so leading is what
  // sets the gap between them — a touch more than the document default so the
  // list breathes without turning into separate blocks.
  #set par(leading: 0.8em)
  #for cat in ctx.skills.data [
    *#cat.at("category", default: "")*: #cat.at("items", default: ()).join(", ") \
  ]
  // Close the section with the same air the other sections leave, so the next
  // heading does not sit tight against the last skills line.
  #v(6pt)
]

#let render-certifications() = [
  = #ctx.certifications.label
  // Certifications read as a bulleted list. The name still carries the credential
  // link, so a long verification URL never takes up space on the page, but the
  // global `#show link: underline` is cancelled here so the list stays quiet.
  #show underline: it => it.body
  #for c in ctx.certifications.data [
    - #grid(
        columns: (1fr, auto),
        align(left)[
          #let url = c.at("url", default: "")
          #linked(strong(c.at("name", default: "")), url)#if c.at("issuer", default: "") != "" [, #c.issuer]#if url != "" [#h(0.3em)#linked(link-icon(), url)]
        ],
        align(right)[#c.at("year", default: "")],
      )
  ]
  // The list carries no per-item trailing space, so close the section with a
  // little air before whatever section follows.
  #v(4pt)
]

#let render-awards() = [
  = #ctx.awards.label
  #for a in ctx.awards.data [
    #grid(
      columns: (1fr, auto),
      align(left)[*#a.at("name", default: "")*#if a.at("issuer", default: "") != "" [, #a.issuer]],
      align(right)[#a.at("year", default: "")],
    )
    #if a.at("description", default: "") != "" [
      #md(a.description)
    ]
    #v(2pt)
  ]
]

#let render-extracurriculars() = [
  = #ctx.extracurriculars.label
  #for ex in ctx.extracurriculars.data [
    #grid(
      columns: (1fr, auto),
      align(left)[*#ex.at("activity", default: "")*],
      align(right)[#ex.at("period", default: "")],
    )
    #for b in ex.at("bullets", default: ()) [
      - #md(b)
    ]
    #v(3pt)
  ]
]

#let renderers = (
  education: render-education,
  experience: render-experience,
  projects: render-projects,
  skills: render-skills,
  certifications: render-certifications,
  awards: render-awards,
  extracurriculars: render-extracurriculars,
)

// Render order is data-driven: header is pinned (rendered above), then each
// section in ctx.__layout.order. The "custom" slot renders unanchored custom
// sections; every section is followed by any custom sections explicitly anchored
// after it. A section renders only if present in ctx (i.e. passed its show_if).
#customs-after("top")
#for sid in ctx.__layout.order {
  if sid != "header" {
    if sid == "custom" {
      customs-unanchored()
    } else if (sid in ctx) and (sid in renderers) {
      (renderers.at(sid))()
    }
    customs-after(sid)
  }
}
#customs-after("end")
