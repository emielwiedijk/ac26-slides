// Get Polylux from the official package repository
#import "@preview/touying:0.8.0": *
#import "@preview/cetz:0.5.2"
#import "@preview/fletcher:0.5.8": diagram, edge, node

// #show: thm-rules        // Must include!

#let thm-env(supplement) = (..args) => {
  let pos = args.pos()
  let (name, body) = if pos.len() == 2 { pos } else { (none, pos.first()) }
  block(width: 100%)[
    *#supplement#if name != none [ (#name)].* #body
  ]
}
#let theorem = thm-env("Theorem")
#let lemma = thm-env("Lemma")
#let definition = thm-env("Definition")
#let corollary = thm-env("Corollary")

#set cite(style: "alphanumeric")
#let list-spacing = 1.2em
#set enum(spacing: list-spacing)
#set list(spacing: list-spacing)

#show "Diffie-Hellman": [Diffie--Hellman]

#show link: set text(blue)

#import themes.simple: *

#show: simple-theme.with(
  color: blue,
  header: [],
  // footer-right: [],
  // config-common(handout: true),
)
#let author-list(authors, affiliations, width: 100%, author-spacing: 0em) = align(center)[
  #show: block.with(width: width)
  #let show-labels = affiliations.len() > 1
  #let keys = affiliations.keys()
  // label -> displayed number (1-based, in order of the affiliations dictionary)
  #let aff-number(key) = {
    let i = keys.position(k => k == key)
    assert(i != none, message: "unknown affiliation label: " + key)
    str(i + 1)
  }

  #(
    authors
      .map(a => {
        let name = if a.at("presenting", default: false) {
          strong(a.name)
        } else {
          a.name
        }
        let label = if show-labels { super(a.affs.map(aff-number).join(",")) }

        box(name + label)
      })
      .join([, #h(author-spacing)])
  )

  #v(0.6em)
  #text(size: 0.7em)[
    #for (key, affiliation) in affiliations [
      #if show-labels [#super(aff-number(key))#h(0.2em)]#affiliation
      #linebreak()
    ]
  ]
]


#title-slide[
  #text(
    36pt,
    weight: "extrabold",
  )[On the Security of KEM Combiners \ Beyond the Strongest Component ]

  #author-list(
    (
      (name: [Yu-Hsuan Huang], affs: ("mpi",)),
      (name: [Jonas Janneck], affs: ("uw",)),
      (name: [Eike Kiltz], affs: ("mpi", "rub")),
      (name: [Krzysztof Pietrzak], affs: ("ista",)),
      (name: [Emiel Wiedijk], affs: ("rub",), presenting: true),
    ),
    (
      mpi: [Max Planck Institute for Security and Privacy],
      uw: [University of Waterloo],
      rub: [Ruhr University Bochum],
      ista: [Institute of Science and Technology Austria],
    ),
    width: 80%,
    author-spacing: 0.5em,
  )
]

== Motivation