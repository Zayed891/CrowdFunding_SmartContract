//SPDX-License-Identifier: MIT

pragma solidity 0.8.30;
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
//fund function, withdraw function, minimum funding amount

contract FundMe{
    uint256 public constant MINIMUM_USD = 50*1e18;
    address public immutable i_owner;

    mapping(address=>uint256) public personToAmount;
    address[] public funders;

    constructor(){
        i_owner = msg.sender;
    }

    function getPrice() internal view returns(uint256){
        AggregatorV3Interface priceFeed = AggregatorV3Interface(
            0x694AA1769357215DE4FAC081bf1f309aDC325306
        );

        (,int256 ans,,,) = priceFeed.latestRoundData();

        return uint256(ans)*10**18;
    }

    function getConversionRate(uint256 ethAmount) internal view returns(uint256){
        uint256 ethPrice = getPrice();
        uint256 ethInUsd = (ethPrice*ethAmount)/10**18;
        return ethInUsd;
    }
    
    function fund() public payable{
        require(getConversionRate(msg.value) >= MINIMUM_USD,"You need to send more ETH");
        personToAmount[msg.sender] += msg.value;
        funders.push(msg.sender);
    }

    modifier onlyOwner(){
        require(msg.sender==i_owner, "You are not the owner");
        _;
    }

    function withdraw() public onlyOwner{
        for(uint256 i=0; i<funders.length; i++){
            address funder = funders[i];
            personToAmount[funder] =0;
        }
        funders = new address[](0);

        (bool success,)=payable(msg.sender).call{value: address(this).balance}("");
        require(success, "Call failed");
    }
}