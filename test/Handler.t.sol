// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/GovernanceToken.sol";


contract Handler is Test {

    GovernanceToken public token;
    address[] public users;
    address public alice = address(1);
    address public bob = address(2);
    address public charlie = address(3);

    constructor(GovernanceToken _token){
        token = _token;
        users.push(address(1));
        users.push(address(2));
        users.push(address(3));
    }


    // transfer()

    function transfer(uint256 senderSeed,uint256 receiverSeed,uint256 amount) public {

        uint256 senderIndex = senderSeed % users.length;
        uint256 receiverIndex = receiverSeed % users.length;
        address sender = users[senderIndex];
        address receiver = users[receiverIndex];

        if(sender == receiver) return;

        uint256 balance = token.balanceOf(sender);
        
        if (balance == 0) return;

        amount = bound(amount, 1, balance);

        vm.prank(sender);

        token.transfer(receiver, amount);
    }

    //approve()

    function approve(uint256 ownerSeed,uint256 spenderSeed,uint256 amount)
    public
    {
        uint256 ownerIndex = ownerSeed % users.length;
        uint256 spenderIndex = spenderSeed % users.length;

        address owner = users[ownerIndex];
        address spender = users[spenderIndex];

        if(owner == spender) return;

        vm.prank(owner);
        token.approve(spender, amount);
    }



    // burn()
    function burn(uint256 senderSeed,uint256 amount)
    public { 

        uint256 senderIndex = senderSeed % users.length;
        address sender = users[senderIndex];

        uint256 balance = token.balanceOf(sender);
        
        if (balance == 0) return;

        amount = bound(amount, 1, balance);

        vm.prank(sender);

        token.burn(amount);

    }



    function transferFrom( uint256 ownerSeed,uint256 spenderSeed, uint256 receiverSeed,uint256 amount)
    public
    {
   
        uint256 ownerIndex = ownerSeed % users.length;
        uint256 spenderIndex = spenderSeed % users.length;
        uint256 receiverIndex = receiverSeed % users.length;
        
        address owner = users[ownerIndex];
        address spender =users[spenderIndex];
        address receiver = users[receiverIndex];

        uint256 balance = token.balanceOf(owner);

        if (balance == 0) return;

        amount = bound(amount, 1, balance);

        vm.prank(owner);

        token.approve(spender,amount);

        vm.prank(spender);

        token.transferFrom(owner,receiver,amount);
}
    
}


