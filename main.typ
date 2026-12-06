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
  config-common(handout: true),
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

// Notation used on several slides; defined up front so slides can be
// reordered freely.
#let PKE = math.sans("PKE")
#let KEM = math.sans("KEM")
#let INDCPA = math.sans("IND-CPA")
#let INDCCA = math.sans("IND-CCA")
#let OWPCCA = math.sans("OW-PCCA")
#let OWCPA = math.sans("OW-CPA")
// As ordinary symbols, so there is no space before the following hyphen.
#let otensor = math.class("normal", math.times.o)
// Brackets that do not grow with the hats.
#let of(body) = math.lr($bracket.l body bracket.r$, size: 1em)
#let Enc = math.sans("Enc")

#let KGen = math.sans("KGen")
#let Encap = math.sans("Encap")
#let Decap = math.sans("Decap")
#let sk = math.sans("sk")
#let pk = math.sans("pk")
// In Diffie-Hellman, the public key is A = g^a. (Single letters are not looked
// up in math mode, hence the longer name; use it as `#Apk`.)
#let Apk = $A$

// A party in a box (its state is private): picture, name and the algorithms
// it runs. Both parties have the same box size.
#let party-height = 8.2em
#let party(pos, file, name, label, algorithms) = node(
  pos,
  // Top-aligned, so the pictures and names line up in both boxes.
  box(
    height: party-height - 1em, // minus the insets
    align(top + center, stack(
      dir: ttb,
      spacing: 0.5em,
      image(file, height: 4em),
      text(size: 0.75em)[#label \ #text(size: 0.9em, algorithms)],
    )),
  ),
  name: name,
  width: 9em,
  height: party-height,
  inset: 0.5em,
  stroke: 1pt,
  corner-radius: 4pt,
)

// Alice sends the public key, Bob answers with the ciphertext.
// Eve listens in on the channel from outside the (private) boxes.
// `alice` and `bob` are the algorithms each party runs; `pk-label` and
// `c-label` label the arrows. The footprint does not depend on the content,
// so slides using this picture line up exactly.
#let kem-diagram(alice, bob, pk-label, c-label) = diagram(
  spacing: (3.5cm, 0cm),
  edge-stroke: 1pt,
  party((0, 0), "images/alice.png", <alice>, [Alice], alice),
  party((2, 0), "images/bob.png", <bob>, [Bob], bob),
  // Positive shifts: the public key goes on top, the ciphertext below it.
  // Both labels sit above their arrow (for a leftward arrow, that is "right").
  edge(
    <alice>,
    <bob>,
    "-|>",
    label: text(size: 0.8em, pk-label),
    shift: 0.8em,
    label-side: left,
    label-sep: 0.1em,
  ),
  edge(
    <bob>,
    <alice>,
    "-|>",
    label: text(size: 0.8em, c-label),
    shift: 0.8em,
    label-side: right,
    label-sep: 0.1em,
  ),
  node(
    (1, 0.55),
    stack(
      dir: ttb,
      spacing: 0.3em,
      image("images/eve.png", height: 2em),
      text(size: 0.75em)[Eve],
    ),
    name: <eve>,
    inset: 0pt,
  ),
)

// A comic speech bubble with a tail pointing up, 4.5em from its left (or
// right) edge: under the middle of a party's box. The ellipse is drawn over the
// base of the tail, so the outline is seamless.
#let speech-bubble(body, tail: left) = context {
  let shape = ellipse(
    inset: (x: 1em, y: 0.4em),
    fill: white,
    stroke: 1pt,
    align(center, body),
  )
  let tail-x = if tail == left { 4.5em } else { measure(shape).width - 4.5em }
  stack(
    dir: ttb,
    spacing: -0.8em,
    pad(left: tail-x - 0.8em, polygon(
      fill: white,
      stroke: 1pt,
      (0.8em, 0em),
      (0em, 1.6em),
      (1.6em, 1.6em),
    )),
    shape,
  )
}

// The picture, centred. With `bubble`, a speech bubble for Alice (or Bob, with
// `bubble-side: right`) is drawn below the picture without taking up space, so
// nothing moves between slides that use `kem-picture`.
// With `title`, the name of the KEM is shown between the two boxes.
#let kem-picture(title: none, bubble: none, bubble-side: left, ..args) = context {
  let pic = kem-diagram(..args)
  let size = measure(pic)
  let shape = if bubble != none { speech-bubble(bubble, tail: bubble-side) }
  let dx = if bubble-side == left { 0pt } else {
    size.width - measure(shape).width
  }
  align(center, box(width: size.width, height: size.height, {
    pic
    place(top + center, dy: 0.3em, title)
    place(top + left, dx: dx, dy: party-height + 0.1em, shape)
  }))
}

#let generic-kem-args = (
  [$(pk, sk) <- KGen()$ \ $k := Decap(sk, c)$],
  [$(k, c) <- Encap(pk)$],
  $pk$,
  $c$,
)
#let generic-kem-picture = kem-picture(..generic-kem-args)

// Diffie-Hellman: pk = A = g^a, c = B = g^b, k = g^(a b).
#let dh-kem-args = (
  [$a <- ZZ_p$, $#Apk := g^a$ \ $k := B^a$],
  [$b <- ZZ_p$, $B := g^b$ \ $k := #Apk^b$],
  Apk,
  $B$,
)
#let dh-kem-picture = kem-picture(..dh-kem-args)

// ML-KEM (lattice-based): the algorithms are the generic ones, the name of the
// KEM is shown as a title between the boxes.
#let mlkem-picture(..args) = kem-picture(
  title: [*ML-KEM*],
  ..args,
  ..generic-kem-args,
)

// One game: what the challenger does, what it sends, and what it expects back.
#let pke-game(name, m, c, space, enc, key, answer) = (
  body: [
    *#name* \
    $#m <- #space$ \
    $#c <- #enc;(#key, #m)$
  ],
  send: $#key, #c$,
  receive: answer,
)
#let dh-game = (
  body: [
    *Diffie-Hellman* \
    $a, b <- ZZ_p$ \
    $A := g^a$, $B := g^b$
  ],
  send: $A, B$,
  receive: $K$,
)

// Two games, played by a single adversary.
#let tensor-game(top, bottom) = {
  let row(i, y, game) = {
    let C = label("game" + str(i))
    let A = label("adv" + str(i))
    (
      node(
        (0, y),
        text(size: 0.75em, game.body),
        name: C,
        width: 11em,
        height: 4.4em,
        stroke: 1pt,
        corner-radius: 4pt,
      ),
      // Invisible end point of the arrows, inside the adversary's box.
      node((1, y), none, name: A, width: 6em, height: 4.4em, stroke: none),
      edge(
        C,
        A,
        "-|>",
        text(size: 0.8em, game.send),
        shift: 0.7em,
        label-side: left,
        label-sep: 0.1em,
      ),
      edge(
        A,
        C,
        "-|>",
        text(size: 0.8em, game.receive),
        shift: 0.7em,
        label-side: left,
        label-sep: 0.1em,
      ),
    )
  }
  diagram(
    spacing: (8em, 0.8em),
    edge-stroke: 1pt,
    ..row(1, 0, top),
    ..row(2, 1, bottom),
    // One adversary for both games.
    node(
      enclose: (<adv1>, <adv2>),
      inset: 0pt,
      stroke: 1pt,
      corner-radius: 4pt,
    ),
    node((1, 0.5), image("images/eve.png", height: 4em), stroke: none),
  )
}

== Context

#generic-kem-picture

- *Goal*: Alice and Bob want to establish a shared key $k$ #pause
- *Tool*: Key Encapsulation Mechanism (KEM) $= (KGen, Encap, Decap)$

== Diffie-Hellman

// Same picture as before; it becomes concrete in the second step. In the third
// step Alice speaks up, in the space where the bullets were.
// The alternatives take the space of the largest one, so nothing moves.
#alternatives-match(
  (
    "1": [
      #generic-kem-picture
      - *Question*: Which KEM should Alice and Bob use?
    ],
    "2": [
      #dh-kem-picture
      - *Question*: Which KEM should Alice and Bob use?
      - *Diffie-Hellman*: $g$ generates a cyclic group $GG$ of prime order $p$
    ],
    "3": kem-picture(..dh-kem-args, bubble: [But what about \ quantum computers?]),
  ),
  position: top + left,
)

== Post-quantum cryptography

// Same structure as the previous slide; this time Bob speaks up.
#alternatives-match(
  (
    "1": [
      #generic-kem-picture
      - *Post-quantum cryptography*: believed to resist quantum computers
    ],
    "2": [
      #mlkem-picture()
      - *Post-quantum cryptography*: believed to resist quantum computers
      - *ML-KEM*: NIST standardized lattice-based KEM
    ],
    "3": mlkem-picture(
      bubble: [But what if the lattice assumptions \ are weaker than we think?],
      bubble-side: right,
    ),
  ),
  position: top + left,
)

== KEM combiners

// Subscripts for the two component KEMs (multi-letter names, so they are
// looked up in math mode).
#let DH = math.upright("DH")
#let PQ = math.upright("PQ")
// The combiner is a single KEM: one `KGen` and one `Encap`, with both
// components as input and output.
#let combiner-args = (
  [$(pk_DH, sk_DH), (pk_PQ, sk_PQ)$ \ $<- KGen()$],
  [$(k_DH, c_DH), (k_PQ, c_PQ)$ \ $<- Encap(pk_DH, pk_PQ)$],
  $(pk_DH, pk_PQ)$,
  $(c_DH, c_PQ)$,
)

#kem-picture(..combiner-args)

- *Combiner*: run both KEMs in parallel #pause
- *Selling point*: combines the security of both KEMs

== Formal security of combiners

#let Adv = math.sans("Adv")
#let Comb = math.sans("Comb")

- *Combiner*: $Comb$, built from the two KEMs $DH$ and $PQ$
- *Advantage* $Adv_"KEM"$: how well an efficient adversary can break KEM #pause
- *Classical guarantee*: $Comb$ is as secure as its *strongest component*
  $ Adv_Comb lt.eq min {Adv_DH, Adv_PQ} $ #pause
- *Goal*: breaking combiner requires breaking both
  $ Adv_Comb lt.eq Adv_DH dot.c Adv_PQ $

// == Two post-quantum KEMs

// #let pq-combiner-args = (
//   [$(pk_1, sk_1), (pk_2, sk_2)$ \ $<- KGen()$],
//   [$(k_1, c_1), (k_2, c_2)$ \ $<- Encap(pk_1, pk_2)$],
//   $(pk_1, pk_2)$,
//   $(c_1, c_2)$,
// )

// #alternatives-match(
//   (
//     "1": kem-picture(
//       ..combiner-args,
//       bubble: [But against quantum computers, \ we only have ML-KEM!],
//     ),
//     "2-": [
//       #kem-picture(..pq-combiner-args)
//       - *Idea*: combine post-quantum KEMs with _different_ assumptions
//       - *Example*: ML-KEM (lattices) + HQC (codes)
//     ],
//   ),
//   position: top + left,
// )

== Can we get a product bound?

- *Hope*: breaking $Comb$ requires breaking _both_ KEMs
  $ Adv_Comb lt.eq Adv_DH dot Adv_PQ $ #pause
- *Barrier*: hardness amplification fails in general #box[(Dodis et al., TCC '12)] #pause
- *Reductions*: need #box[$approx 1 \/ (epsilon_1 epsilon_2)$] runs of a solver
  to see it succeed once

== Our contributions


== Our approach: joint security

#let joint = $Adv_(DH times.o PQ)$

- *Idea*: reduce to a _joint_ assumption on both components
  $ Adv_Comb lt.eq joint $ #pause
- *Joint game* ($times.o$): solve _both_ instances #pause
- *Never worse* than before: $joint lt.eq min {Adv_DH, Adv_PQ}$

== Limits of generic assumptions

- *Limitation*: with _black-box_ KEMs, no product bound in general #pause
- *Solution*: go beyond black-box and look inside the KEMs #pause
  - Note: we do *not* change the KEM procedures.
- *Fujisaki--Okamoto (FO)*: turns public-key encryption (PKE) into a KEM,
  e.g. ML-KEM and HQC
  - Used by practically all post-quantum KEMs.


== The Fujisaki--Okamoto transform

#let fo-pipeline = {
  let scheme(x, top, bottom) = node(
    (x, 0),
    [#top \ #text(size: 0.8em, bottom)],
    width: 9em,
    height: 3.2em,
    stroke: 1pt,
    corner-radius: 4pt,
  )
  diagram(
    spacing: 7em,
    edge-stroke: 0.8pt,
    scheme(0, $PKE$, [IND-CPA secure]),
    scheme(1, $KEM$, [IND-CCA secure]),
    edge(
      (0, 0),
      (1, 0),
      "=>",
      label: text(size: 0.8em, $sans("FO")$),
      label-side: left,
      label-sep: 0.3em,
    ),
  )
}

#v(1fr)

#align(center, fo-pipeline)

#v(1fr)
#pause
- After a pause add intermediate OW-PCA U/T transform.
- *Our approach*: relate the security of $Comb$ to the _joint_ security of the
  underlying PKEs

#v(1fr)

== Parallel FO transform

== Application DH + KEM
- For example X-Wing: DH + ML-KEM.

== Our contributions: recap

#v(1fr)

#align(center, grid(
  columns: 2,
  column-gutter: 1.5em,
  row-gutter: 1.5em,
  align: left,
  [*FO + FO*], [Post-quantum + post-quantum combiners],
  [*FO + DH*], [Hybrid combiners, e.g. X-Wing],
))

#v(1fr)

#align(center)[Security _beyond_ the strongest component]

#v(1fr)


== Joint one-wayness: how about X-Wing

// The same picture, with Diffie-Hellman in place of the first scheme.
#align(center, tensor-game(
  dh-game,
  pke-game($PKE$, $m^*$, $c^*$, $cal(M)$, $Enc$, $pk$, $m$),
))

#align(center)[*Win* if $K = g^(a b)$ _and_ $m = m^*$]

== The generic group model

- *Product bound for XWing*: proof in an idealised model #pause
- *Generic group model (GGM)*: group elements are random encodings, accessed
  only through an oracle #pause
// Theorem 2 of the paper.
- *Theorem*: _any_ computational search problem $Pi$ gets a product bound with
  Diffie-Hellman in the GGM, for $q$ queries
  $
    Adv_(DH, Pi)^otensor lt.eq
    Adv_Pi dot underbrace(q^2 \/ p, Adv_DH)
  $

== Application to X-Wing

- *X-Wing*: Diffie-Hellman + ML-KEM #pause
- Let search problem to be OW-CPA of $hat(PKE)$, underlying ML-KEM #pause
- *Result*, for $q$ GGM queries
  $
    Adv_(sans("X-Wing"))^INDCCA lt.eq
    Adv_(DH otensor PKE)^(OWCPA)
    attach(lt.eq, t: "GGM")
    Adv_(PKE)^OWCPA dot q^2 \/ p
  $

== Overview

// After Figure 1 of the paper. HHK = Hofheinz, Hövelmanns, Kiltz.
#let overview = {
  let step(from, to, label) = edge(
    from,
    to,
    "=>",
    label: text(size: 0.75em, math.sans(label)),
    label-side: left,
  )
  diagram(
    spacing: (3em, 1.6em),
    node-inset: 0.4em,
    edge-stroke: 0.8pt,
    node((0, 0), [*FO transform* (HHK)]),
    node((0, 1), $INDCPA of(PKE)$),
    node((0, 2), $OWCPA of(hat(PKE))$),
    node((0, 4), $INDCCA of(hat(KEM))$),
    step((0, 1), (0, 2), "T"),
    step((0, 2), (0, 4), "U"),
    node((1, 0), [*Our parallel FO transform*]),
    node((1, 2), $otensor"-"OWCPA of(hat(PKE)_1\, hat(PKE)_2)$),
    node((1, 3), $otensor"-"OWPCCA of(hat(KEM)_1\, hat(KEM)_2)$),
    node((1, 4), $INDCCA of(Comb of(hat(KEM)_1\, hat(KEM)_2))$),
    step((1, 2), (1, 3), "U"),
    step((1, 3), (1, 4), "combine"),
  )
}

#align(center, text(size: 0.85em, overview))

== Conclusion

- *FO + FO*, e.g. two post-quantum KEMs
  $
    Adv_Comb^INDCCA lt.eq
    Adv_(hat(PKE)_1, hat(PKE)_2)^(otensor"-"OWCPA)
  $
- *FO + DH*, e.g. X-Wing, for $q$ queries
  $
    Adv_(sans("X-Wing"))^INDCCA lt.eq
    Adv_(DH, hat(PKE))^otensor
    attach(lt.eq, t: "GGM")
    Adv_(hat(PKE))^OWCPA dot q^2 \/ p
  $

#align(center)[Security _beyond_ the strongest component]

#align(center)[*Thank you for your attention!*]
