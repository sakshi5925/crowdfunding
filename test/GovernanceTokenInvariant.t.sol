// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "forge-std/StdInvariant.sol";
import "../src/GovernanceToken.sol";

import "./Handler.t.sol";

contract GovernanceTokenInvariant is StdInvariant ,Test{

    GovernanceToken token;
    Handler handler;
    
    address alice = address(1);
    address bob = address(2);
    address charlie = address(3);

    function setUp() public {
        token =  new GovernanceToken("Governance Token","GOV",1000);

        token.transfer(alice,300 ether);
        token.transfer(bob,300 ether);
        token.transfer(charlie,400 ether);
        
        handler = new Handler(token);

        targetContract(address(handler));
    }

    function invariant_TotalSupplyEqualsSumOfBalances() public {


        uint256 sum =token.balanceOf(alice) +token.balanceOf(bob) +token.balanceOf(charlie) +token.balanceOf(address(this));

        assertEq(
            sum,
            token.totalSupply()
        );
}



}