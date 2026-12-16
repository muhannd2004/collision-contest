# Collision Contest

A decentralized Ethereum smart contract for hosting a cryptographic hash collision bounty.

* **Hosts a Bounty:** A sponsor locks a 20 ETH prize pool and sets a deadline, a target bit-width, and a maximum bit-difference threshold (`k`).
* **Accepts Submissions:** Participants submit pairs of distinct byte inputs before the deadline in an attempt to find a near-collision (outputs whose leading bits differ by `k` bits or fewer).
* **Tracks Best Results:** Automatically updates the winning threshold as participants find closer collisions.
* **Distributes Rewards:** Once the contest ends, participants who achieved the lowest bit-difference share the 20 ETH prize equally.
* **Handles Refunds:** If nobody beats the initial threshold before the deadline, the sponsor can reclaim the 20 ETH.