// SPDX-License-Identifier: Unlicensed
pragma solidity ^0.8.20;
import "./ContestFunction.sol";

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