// SPDX-License-Identifier: Unlicensed
pragma solidity ^0.8.20;

// “I acknowledge that I am aware of the academic integrity guidelines of this
// course, and that I worked on this assignment independently without any
// unauthorized help”. مهند سيد احمد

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

contract CollisionContest is ContestFunction{

    uint256 public curWidth;
    uint256 public lowestK;
    uint256 public contestEnd;
    address public sponsor;
    bool public sponsorRefunded;
    uint256 public constant PRIZE = 20 ether;
    mapping (address => uint256) public winners;
    mapping (address => bool) public winExists;
    mapping (uint256 => address[]) public orderWinner;

    constructor(uint256 width, uint256 k, uint256 deadline) payable{
        require(msg.value == PRIZE);
        require(width > 0 && width <= 256);
        require(deadline > block.timestamp);
        require(k > 0 && k <= width);
        curWidth = width;
        contestEnd = deadline;
        sponsor = msg.sender;
        lowestK = k;
    }

    error TooEarly(uint time);

    error TooLate(uint time);

    modifier onlyBefore(uint time) {
        if (block.timestamp >= time) revert TooLate(time);
        _;
    }

    modifier onlyAfter(uint time) {
        if (block.timestamp <= time) revert TooEarly(time);
        _;
    }
    
    function submit(bytes calldata x, bytes calldata y) external onlyBefore(contestEnd){
        require(msg.sender != sponsor, "Not You");
        require(keccak256(x) != keccak256(y), "Must be diffrent inputs");

        uint256 diff = uint256(F(x) ^ F(y));
        
        uint256 bitsChanged = 0;
        for (uint256 i = 0; i < curWidth; i++) {

            if (((diff >> (255 - i)) & 1) == 1) bitsChanged++; 
        }

        if (bitsChanged <= lowestK) {
            if(!winExists[msg.sender] || bitsChanged < winners[msg.sender]){
                winners[msg.sender] = bitsChanged;
                winExists[msg.sender] = true;
                orderWinner[bitsChanged].push(msg.sender);
                if(lowestK > bitsChanged) lowestK = bitsChanged;
            }
        }

    }

    function claim() external onlyAfter(contestEnd){
        require(msg.sender != sponsor);
        require(winExists[msg.sender], "User did not win or already claimed prize");
        require(winners[msg.sender] == lowestK, "User did not win");
        
        winExists[msg.sender] = false;

        uint256 size = orderWinner[lowestK].length;

        uint256 share = PRIZE / size;

        (bool success, ) = payable(msg.sender).call{value: share}("");
        require(success, "ETH transfer failed");
    }

    function refundSponsor() external onlyAfter(contestEnd){
        require(msg.sender == sponsor, "You are not the sponsor");
        require(!sponsorRefunded);
        uint256 size = orderWinner[lowestK].length; 
        require(size == 0, "There is atleast one winner");

        sponsorRefunded = true;
        (bool success, ) = payable(msg.sender).call{value: PRIZE}("");
        require(success, "ETH transfer failed");
    }
}