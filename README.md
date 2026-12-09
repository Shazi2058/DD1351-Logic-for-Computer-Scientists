<div align="center">

# ∀ ∃ ⊢ &nbsp; DD1351 · Logic for Computer Scientists

### Teaching a computer to **reason**: a natural-deduction proof checker and a CTL model checker, written from scratch in Prolog

<br>

![Prolog](https://img.shields.io/badge/Prolog-SWI--Prolog-E61B23?style=for-the-badge&logo=swi-prolog&logoColor=white)
![Logic](https://img.shields.io/badge/Natural_Deduction-Propositional_%26_Predicate-6A1B9A?style=for-the-badge)
![CTL](https://img.shields.io/badge/Model_Checking-CTL-00897B?style=for-the-badge)
![Hoare](https://img.shields.io/badge/Hoare_Logic-Program_Verification-F57C00?style=for-the-badge)
![KTH](https://img.shields.io/badge/KTH-Royal_Institute_of_Technology-1954A6?style=for-the-badge)

<br>

[Overview](#-overview) ·
[Repository Map](#-repository-map) ·
[Lab 1](#-lab-1--prolog-foundations) ·
[Lab 2](#-lab-2--natural-deduction-proof-checker) ·
[Lab 3](#-lab-3--ctl-model-checker) ·
[Homework](#-homework-hemtal) ·
[Quick Start](#-quick-start) ·
[Authors](#-authors)

</div>

---

## ✨ Overview

This repository collects our work for **DD1351 – Logic for Computer Scientists** at **KTH Royal Institute of Technology**.

The course asks a simple but deep question: *how do we know a program, a proof or a system is correct?* We answered it from three angles:

| Angle | What we built / proved | Where |
|---|---|---|
| 🧩 **Proof** | A Prolog program that **verifies natural-deduction proofs**, including nested boxes and scoping | `Labs/Lab 2` |
| 🔍 **Model checking** | A Prolog **CTL model checker** that decides whether a property holds in a transition system | `Labs/Lab 3` |
| 🧮 **Program verification** | Written proofs in propositional logic, predicate logic, structural induction and **Hoare logic** | `Hemtal/` |

Both checkers are validated against the course's automated test suites: **59 tests for the proof checker** and **730 tests for the model checker**.

---

## 🗺 Repository Map

```text
DD1351-Logic-for-Computer-Scientists
│
├── 🧪 Labs/
│   ├── Lab 1/                      Prolog warm-up
│   │   ├── Assignment_1.pl         Unification
│   │   ├── Assignment_2.pl         Removing duplicates from a list
│   │   ├── Assignment_3.pl         Sub-lists of a given length
│   │   └── Assignment_4.pl         Path finding in a graph
│   │
│   ├── Lab 2/                      Natural-deduction proof checker
│   │   ├── Proof_checker.pl        The checker
│   │   ├── Correct proof.txt       Example of a valid proof
│   │   ├── incorrect proof.txt     Example of an invalid proof
│   │   ├── Lab_2_Report.pdf
│   │   └── tests/                  23 valid + 36 invalid proofs + runners
│   │
│   └── Lab 3/                      CTL model checker
│       ├── ctl_model_checker.pl    The checker
│       ├── Correct model.txt       Example model + true formula
│       ├── Incorrect model.txt     Example model + false formula
│       ├── Lab report.pdf
│       └── tests/                  247 valid + 483 invalid models + runner
│
└── 📝 Hemtal/                      Homework solutions (in Swedish)
    ├── Hemtal 1.pdf                Propositional natural deduction
    ├── Hemtal 2.pdf                Predicate logic: formalisation & proofs
    ├── Hemtal 3.pdf                Recursive definitions & structural induction
    └── Hemtal 4.pdf                Hoare logic: partial correctness
```

---

## 🧩 Lab 1 · Prolog Foundations

Four warm-up exercises covering the core ideas of logic programming.

| File | Concept | Example query |
|---|---|---|
| `Assignment_1.pl` | **Unification** of compound terms | `?- T = f(a,Y,Z), T = f(X,X,b).` |
| `Assignment_2.pl` | **Recursion** and accumulators: `remove_duplicates/2` | `?- remove_duplicates([1,2,3,2,4,1,3,4], E).` → `E = [1,2,3,4]` |
| `Assignment_3.pl` | **Backtracking** over sub-lists: `partstring/3` | `?- partstring([a,b,c,d,e,f], 3, F).` |
| `Assignment_4.pl` | **Graph search** with cycle avoidance: `find_path/3` | `?- find_path(1, 6, Path).` → `Path = [1,2,3,5,6]` |

---

## 🧩 Lab 2 · Natural-Deduction Proof Checker

A Prolog program that reads a proof from a file and decides whether it is **valid**: every line must follow from earlier lines by a legal rule, assumptions must be discharged correctly, and the last line must be the goal.

### 📥 Input format

A proof file contains three Prolog terms: **premises**, **goal**, and the **proof** itself, where a nested list is a *box* that opens with an `assumption`.

```prolog
[neg(or(p, q))].          % premises
neg(p).                   % goal

[                         % proof
    [1, neg(or(p, q)), premise],
    [                                       % ┌── box
        [2, p, assumption],                 % │
        [3, or(p, q), orint1(2)],           % │
        [4, cont, negel(3, 1)]              % └──
    ],
    [5, neg(p), negint(2, 4)]
].
```

### ⚙️ How it works

```mermaid
flowchart TD
    A([verify/1]) --> B[Read premises, goal, proof]
    B --> C{Last line = goal?}
    C -- no --> X([❌ rejected])
    C -- yes --> D[check_lines/3]
    D --> E{Next item is a box?}
    E -- yes --> F[Check assumption,<br/>recurse inside the box<br/>with extended history]
    E -- no --> G[check_line/3<br/>apply the rule]
    F --> H{More items?}
    G --> H
    H -- yes --> E
    H -- no --> OK([✅ valid])
```

- **Scoping by construction.** Each line is checked against a `Previous` list of already-proven lines. Lines inside a box are checked with the box's history, but are never added to the outer history, so Prolog's own structure stops them being used outside the box. A closed box can only be used as a whole, by rules like `impint`, `negint`, `orel` and `pbc`.
- **One clause per rule.** Each inference rule is a single `check_line/3` clause. The Law of Excluded Middle is literally a one-line fact.

### 📚 Supported rules

| Group | Rules |
|---|---|
| Basics | `premise` · `assumption` · `copy` |
| Conjunction | `andint` · `andel1` · `andel2` |
| Disjunction | `orint1` · `orint2` · `orel` |
| Implication | `impint` · `impel` |
| Negation | `negint` · `negel` · `negnegint` · `negnegel` · `contel` |
| Derived / classical | `mt` (Modus Tollens) · `pbc` (Proof by Contradiction) · `lem` |

### ✅ Testing

`tests/` contains **23 valid** and **36 invalid** proofs. According to our lab report, the checker passed all of them.

---

## 🔍 Lab 3 · CTL Model Checker

A Prolog **model checker for Computation Tree Logic**. Given a transition system (a Kripke structure), a start state and a CTL formula, it decides whether the formula holds, with proper **cycle handling** so that searches on looping systems terminate.

### 📥 Input format

Four terms: **transitions**, **labeling**, **start state**, **formula**.

```prolog
% 1. Transitions (adjacency lists)
[ [idles,          [authenticatings, idles]],
  [authenticatings,[granteds, errors]],
  [granteds,       [idles]],
  [errors,         [resettings]],
  [resettings,     [idles]] ].

% 2. Labeling
[ [idles,[idle]], [authenticatings,[authenticating]], [granteds,[granted]],
  [errors,[error]], [resettings,[resetting]] ].

% 3. Start state
idles.

% 4. Formula
and(ef(granted), ef(error)).
```

The example above is the following system, in which both *granted* and *error* are reachable from `idles`:

```mermaid
stateDiagram-v2
    direction LR
    [*] --> idles
    idles --> idles
    idles --> authenticatings
    authenticatings --> granteds
    authenticatings --> errors
    granteds --> idles
    errors --> resettings
    resettings --> idles
```

### 🧠 Supported logic

| Category | Syntax |
|---|---|
| Atoms & literals | `p` · `neg(p)` |
| Boolean | `and(F,G)` · `or(F,G)` |
| Next | `ax(F)` · `ex(F)` |
| Globally | `ag(F)` · `eg(F)` |
| Eventually | `af(F)` · `ef(F)` |

### 🔬 Design highlights

- **Visited-state set.** An accumulator `U` records states on the current path. `AG` and `EG` succeed on revisiting a state (a cycle satisfies "forever"), while `AF` and `EF` refuse to loop, so unfulfilled "eventually" properties correctly fail.
- **Universal vs. existential.** `check_all/5` evaluates a formula on *every* successor (for `AX`, `AG`, `AF`), while the existential operators use `member/2` to pick *some* successor and rely on backtracking.
- **Direct mapping from semantics to code.** Each CTL operator is two or three Prolog clauses mirroring its inductive definition.

### ✅ Testing

`tests/` contains **247 valid** and **483 invalid** models. According to our lab report, the checker passed all of them.

---

## 📝 Homework (Hemtal)

Written solutions to the course's problem sets. **These PDFs are written in Swedish.**

| Set | Topics |
|---|---|
| [**Hemtal 1**](Hemtal/Hemtal%201.pdf) | Formalising everyday reasoning as a propositional **sequent** and proving it with **natural deduction** |
| [**Hemtal 2**](Hemtal/Hemtal%202.pdf) | **Predicate logic**: translating statements about a pixel grid into formulas (∀, ∃, equality) and proving a first-order sequent |
| [**Hemtal 3**](Hemtal/Hemtal%203.pdf) | **Recursive definitions** over formulas (variable occurrences, connectives, double-negation detection) and proofs by **structural induction** |
| [**Hemtal 4**](Hemtal/Hemtal%204.pdf) | **Hoare logic**: choosing pre/postconditions, loop **invariants**, and proving **partial correctness** of `if` and `while` programs |

---

## 🚀 Quick Start

### Prerequisites

[SWI-Prolog](https://www.swi-prolog.org/Download.html) (`swipl`)

### Lab 1 · Try the assignments

```bash
cd "Labs/Lab 1"
swipl Assignment_2.pl
?- remove_duplicates([1,2,3,2,4,1,3,4], E).
```

### Lab 2 · Run the proof checker

```bash
cd "Labs/Lab 2"

# A single proof
swipl -s Proof_checker.pl -g "(verify('Correct proof.txt') -> writeln('✔ valid') ; writeln('✘ invalid')), halt."

# The whole test suite
cd tests
swipl -g "['run_all_tests.pl'], run_all_tests('../Proof_checker.pl')" -g halt
```

> GNU Prolog user? Use `run_all_tests_gprolog.pl` instead.

### Lab 3 · Run the model checker

```bash
cd "Labs/Lab 3"

# A single model
swipl -s ctl_model_checker.pl -g "(verify('Correct model.txt') -> writeln('✔ holds') ; writeln('✘ does not hold')), halt."

# The whole test suite
cd tests
swipl -g "['run_all_tests.pl'], run_all_tests('../ctl_model_checker.pl')" -g halt
```

---

## 🧰 Tech & Concepts

| | |
|---|---|
| **Language** | Prolog (SWI-Prolog) |
| **Techniques** | Unification · backtracking · accumulators · cycle detection · reading structured input with `read/1` |
| **Logic** | Natural deduction · predicate logic · structural induction · CTL · Hoare logic |
| **Reference** | Huth & Ryan, *Logic in Computer Science: Modelling and Reasoning about Systems* (2nd ed.) |

---

## 👥 Authors

| | Contribution |
|---|---|
| **Muhammad Shahwaiz Abbasi** | Labs 1,2 & 3 (shared) · Hemtal 1–4 |
| **Husien Jewad** | Labs 1,2 & 3 (shared) |

Lab work was done in pairs with equal contribution; see each lab report for the detailed split.

---

## 🎓 Academic Integrity

This repository documents coursework for **DD1351** at KTH and is shared as a portfolio and reference. If you are a current student, please use it for inspiration only and follow your course's collaboration and plagiarism rules.

<div align="center">

<br>

**Made with 🧠, Prolog and a lot of `trace.` at KTH**

</div>
