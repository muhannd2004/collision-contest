// SPDX-License-Identifier: Unlicensed
pragma solidity ^0.8.20;

contract ContestFunction {
    bytes32 internal constant IV =
    0x6a09e667bb67ae853c6ef372a54ff53a510e527f9b05688c1f83d9ab5be0cd19;
    uint256 public constant MAX_LEN = 256; // cap for gas safety
    function F(bytes memory x) public pure returns (bytes32 h) {
        uint256 n = x.length;
        require(n > 0 && n <= MAX_LEN, "bad length");
        h = IV;
        for (uint256 i = 0; i < n; i += 32) {
            uint256 acc = 0;
            for (uint256 j = 0; j < 32; j++) {
                if (i + j < n) {
                acc |= uint256(uint8(x[i + j])) << (8 * (31 - j));
                }
                // missing bytes stay 0 (zero padding)
            }
            h = keccak256(abi.encodePacked(h, bytes32(acc)));
        }
    }
}