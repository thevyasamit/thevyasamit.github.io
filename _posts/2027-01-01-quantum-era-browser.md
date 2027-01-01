---
title: "Why Your Browser Is Already Preparing for the Quantum Era"
date: 2027-01-01 00:01:32 -0500
tags: [tech, ai]
authorship: ai-assisted
description: >-
  How your browser agrees on a secret in public, why AI and quantum computers
  put that math at risk, and how post-quantum cryptography helps.
---

Much of the world runs on computers, and almost everything we do today requires an internet connection. But have you ever wondered what happens behind the scenes when you visit an HTTPS website?

Before you even see the website or enter your login credentials, your browser and the website's server typically perform what's called a TLS (Transport Layer Security) handshake.

Your operating system or browser maintains a collection of trusted root certificates, while the server is configured with its own digital certificate and private key. During the handshake, your browser verifies the server's identity, and both sides establish a shared secret from which encryption keys are derived.

Now, here's the interesting part. How do two systems establish a shared secret without explicitly exchanging it?

## A little math behind the scenes

Let's take a simplified example of the Diffie–Hellman key exchange.

Both systems publicly agree on a base of 2 and a modulus of 23. Your browser privately chooses 5, while the server privately chooses 7.

For those unfamiliar with modular arithmetic, modulo simply gives us the remainder after division. For example, 32&nbsp;mod&nbsp;23&nbsp;=&nbsp;9.

<figure>
  <img src="/images/posts/quantum-era-browser/diffie-hellman.png" width="2592" height="1332" alt="Diagram of a Diffie–Hellman key exchange with public base 2 and modulus 23. The browser keeps 5 private and sends 9. The server keeps 7 private and sends 13. An eavesdropper sees only the public values, while both sides compute the shared secret 4.">
  <figcaption>Figure 1. A simplified Diffie–Hellman key exchange over a public communication channel.</figcaption>
</figure>

Notice how both systems independently arrive at 4, without ever transmitting their private numbers or the shared secret itself.

Mathematically, this works because

<div class="math">
<math display="block" aria-label="(g^a)^b ≡ (g^b)^a ≡ g^(ab) (mod p)"><msup><mrow><mo>(</mo><msup><mi>g</mi><mrow><mi>a</mi></mrow></msup><mo>)</mo></mrow><mrow><mi>b</mi></mrow></msup><mo>≡</mo><msup><mrow><mo>(</mo><msup><mi>g</mi><mrow><mi>b</mi></mrow></msup><mo>)</mo></mrow><mrow><mi>a</mi></mrow></msup><mo>≡</mo><msup><mi>g</mi><mrow><mi>a</mi><mi>b</mi></mrow></msup><mspace width="1em"/><mrow><mo>(</mo><mi>mod</mi><mspace width="0.3em"/><mi>p</mi><mo>)</mo></mrow></math>
</div>

In our example,

<div class="math">
<math display="block" aria-label="2^(5 × 7) mod 23 = 2^(7 × 5) mod 23 = 4"><msup><mn>2</mn><mrow><mn>5</mn><mo>×</mo><mn>7</mn></mrow></msup><mspace width="0.3em"/><mi>mod</mi><mspace width="0.3em"/><mn>23</mn><mo>=</mo><msup><mn>2</mn><mrow><mn>7</mn><mo>×</mo><mn>5</mn></mrow></msup><mspace width="0.3em"/><mi>mod</mi><mspace width="0.3em"/><mn>23</mn><mo>=</mo><mn>4</mn></math>
</div>

Real-world implementations use substantially larger numbers or other mathematical structures, such as elliptic curves.

The resulting encryption keys typically reside in memory for the duration of the connection. Multiple API requests can reuse that connection, and TLS session resumption allows subsequent connections to be established more efficiently.

## How hard is it to guess the secret?

Suppose an attacker records the key exchange from our example. They know the base is 2, the modulus is 23, and the browser sent 9. To find the browser's private number, they need the power of 2 that leaves a remainder of 9.

With numbers this small, they can try every option. The powers of 2 give remainders of 2, 4, 8, 16, and 9, so the fifth attempt reveals that the private number is 5.

Real keys make this kind of search hopeless. For a 256-bit elliptic curve such as P-256, the best well-established attack needs roughly 2<sup>128</sup> steps. A billion computers, each performing a billion steps per second, would need around 10 trillion years. The universe is about 14 billion years old.

However, there is no mathematical proof that a faster method cannot exist. Our confidence comes from decades of experts searching for one without success. In 2026, AI models joined that search.

## 2026: AI starts doing state-of-the-art math

On December 2, US agencies announced that AI companies had disclosed discoveries affecting some of the cryptography in use today. The same day, Amazon, Anthropic, Apple, Cloudflare, Google, Microsoft, OpenAI, and Oracle jointly backed a faster move to post-quantum cryptography.

On December 5, Anthropic and OpenAI said their unreleased models had separately found weaknesses in the mathematics behind some of the cryptography that protects the internet. They did not name the affected algorithms and said there was no immediate threat to the public. The New York Times, citing unnamed sources, reported that the finding involved elliptic curves.

In mid-December, a researcher at Tsinghua University released a paper, written largely with an OpenAI model, claiming a new type of attack on elliptic curves. By his own rough estimate, it would be millions of times slower than the best existing attack on a 256-bit curve, and the paper has not been fully reviewed. Its significance is that AI is now helping produce new approaches to a problem that experts have studied for decades.

On December 18, Microsoft moved its target for adopting post-quantum cryptography in its critical products from 2029 to the end of 2027. On December 30, the US government published a list of algorithms to replace first. It includes DSA, some older Diffie–Hellman groups, and many widely used elliptic curves, including P-256.

## Where does quantum computing come into the picture?

In 1994, mathematician Peter Shor designed a quantum algorithm that can efficiently solve the problems behind RSA, Diffie–Hellman, and elliptic curves. Running it against real-world keys would take a far larger and more reliable quantum computer than any that exists today.

Replacing cryptography across the internet takes many years, so researchers started working on alternatives long before such a machine was close. Those alternatives are called post-quantum cryptography. They run on the phones, laptops, and servers we already use, and they are based on mathematical problems believed to be hard for both classical and quantum computers.

## Why not just build protection from AI?

Encryption can't tell whether an attack was discovered by a person or by an AI model. If a model finds a faster algorithm for breaking elliptic curves, that algorithm works for anyone who has it. The defense is the same either way: stop relying on the weakened problem and move to cryptography built on a different one. Post-quantum cryptography provides that alternative, and NIST has had standards ready since 2024.

The new standards need the same scrutiny. In November 2026, Anthropic published a theoretical quantum attack on certain lattice problems, the family of mathematics behind several of them. Independent cryptographers concluded that it is far too expensive to threaten those standards today, but they expect the attack to improve.

## Your browser has already started

Since the early days of the internet, we've continuously evolved our security mechanisms alongside advancements in computing. We moved from HTTP to widespread HTTPS, and now we're upgrading the cryptography behind HTTPS itself.

Google has already introduced hybrid post-quantum key exchange in Chrome, combining traditional cryptography with ML-KEM, a standardized post-quantum algorithm. An attacker would have to break both to recover the shared secret.

What's fascinating about this transition is that we're preparing for future threats while protecting information that already exists today.

## References

- [IETF: The TLS 1.3 Protocol](https://www.rfc-editor.org/rfc/rfc8446.html)
- [IETF: Diffie–Hellman Key Agreement Method](https://www.rfc-editor.org/rfc/rfc2631.html)
- [NIST: What Is Post-Quantum Cryptography?](https://www.nist.gov/cybersecurity-and-privacy/what-post-quantum-cryptography)
- [CISA, NSA and ONCD: Joint Statement, December 2, 2026](https://www.cisa.gov/news-events/news/joint-statement-recent-advances-cryptographic-and-cybersecurity-capabilities)
- [Anthropic and OpenAI: Joint Statement on Cryptography, December 5, 2026](https://www.anthropic.com/news/joint-statement-cryptography)
- [The New York Times: Report on the elliptic curve finding, December 7, 2026](https://www.nytimes.com/2026/12/07/us/politics/nsa-encryption-ai.html)
- [Scott Aaronson: Blog post on Kaiyi Zhang's elliptic curve result, December 16, 2026](https://scottaaronson.blog/?p=10496)
- [CNBC: Microsoft accelerates post-quantum readiness to 2027](https://www.cnbc.com/2026/12/18/microsoft-post-quantum-cryptography.html)
- [NIST: USG Follow-Up Joint Statement on Post-Quantum Cryptography, December 30, 2026](https://www.nist.gov/news-events/news/2026/12/usg-follow-joint-statement-post-quantum-cryptography)
- [Cryptography Incident Review Group: Statement on the lattice research](https://cirg.org/statements/1/)
- [NIST: Statement on recent research and cryptographic security](https://www.nist.gov/pqc/nist-statement-implications-recent-research-cryptographic-security)
- [Google Security Blog: A New Path for Kyber on the Web](https://security.googleblog.com/2024/09/a-new-path-for-kyber-on-web.html)
