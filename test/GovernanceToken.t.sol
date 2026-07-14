// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";  // Foundry's testing library
import "../src/GovernanceToken.sol";

contract GovernanceTokenTest is Test {

    GovernanceToken token;

    event Transfer(address indexed from,address indexed to,uint256 amount);
    event Approval(address indexed owner,address indexed spender,uint256 amount);

    address alice = address(1);
    address bob = address(2);
    address charlie=address(3);


    function setUp() public {
    token = new GovernanceToken(
        "Governance Token",
        "GOV",
        1000
    );

    }

    //constructor test

    function testOwnerIsSetCorrectly() public view {
        assertEq(token.owner(), address(this));
    }

    function testNameIsCorrect() public view {
        assertEq(token.name(), "Governance Token");
    }

    function testSymbolIsCorrect() public view {
        assertEq(token.symbol(), "GOV");
    }

    function testInitialSupply() public view {
        assertEq(token.totalSupply(), 1000 * 10 ** 18);
    }

    function testDecimals() public view {
        assertEq(token.decimals(), 18);
    }

    function testOwnerBalance() public view {
        assertEq(token.balanceOf(address(this)), 1000 * 10 ** 18);
    }   

    // transfer test

    function testTransferSuccess() public {
        token.transfer(alice,100 ether);

        assertEq(token.balanceOf(alice),100 ether);
        assertEq(token.balanceOf(address(this)),900 ether);

    }

    function testAliceTransfersToBob() public {
        
        token.transfer(alice,200 ether);
        vm.prank(alice);
        token.transfer(bob,50 ether);
        assertEq(token.balanceOf(alice),150 ether);
        assertEq(token.balanceOf(bob), 50 ether);

    }

    function testTransferFailsForInsufficientBalance() public {
        vm.prank(alice);
        vm.expectRevert("Insufficient balance");
        token.transfer(bob,100 ether);
    }   
    

    function testTransferEmitsEvent() public {

    vm.expectEmit();

    emit Transfer(
        address(this),
        alice,
        100 ether
    );

    token.transfer(
        alice,
        100 ether
    );
    }


    function testMultipleTransactionsFromAlice() public {

        token.transfer(alice,200 ether);

        vm.startPrank(alice);

        token.approve(bob, 100 ether);
        token.transfer(bob, 50 ether);
        token.burn(10 ether);

        vm.stopPrank();

        assertEq(token.balanceOf(alice), 140 ether);
        assertEq(token.balanceOf(bob), 50 ether);
        assertEq(token.allowance(alice,bob),100 ether);
        assertEq(token.totalSupply(),990 ether);

        
    }


    // fuzzing 

    function testFuzzTransfer(uint256 amount ) public {
        amount=bound(amount,1,1000 ether);

        token.transfer(alice,amount);
        assertEq(token.balanceOf(alice),amount);

        assertEq(token.balanceOf(address(this)),1000 ether - amount);
    }


    // approval test 

    function  testApproveSuccess() public { 
        token.transfer(alice,500 ether);
        vm.prank(alice);
        token.approve(bob,100 ether);
        assertEq(token.allowance(address(alice),bob),100 ether);

    }

    function testApproveUpdatesAllowance() public {
        token.transfer(alice,500 ether);
        vm.prank(alice);
        token.approve(bob,100 ether);
        vm.prank(alice);
        token.approve(bob,300 ether);

        assertEq(token.allowance(alice,bob),300 ether);

    }

    function testApproveFailsForZeroAddress() public {
        
        vm.expectRevert("invalid address");
        token.approve(address(0),100 ether);

    }


    function testApproveEmitsEvent() public {

        vm.expectEmit();

        emit Approval(address(this),bob,100 ether);

        token.approve(bob,100 ether);

    }

    // testTransferFrom test

    function testTransferFromSuccess() public {

        token.transfer(alice,500 ether);

        vm.prank(alice);

        token.approve(bob,200 ether);

        vm.prank(bob);

        token.transferFrom(alice,charlie,150 ether);

        assertEq(token.balanceOf(alice),350 ether);

        assertEq(token.balanceOf(bob),0 ether);

        assertEq(token.balanceOf(charlie),150 ether);

        assertEq(token.allowance(alice,bob),50 ether);

    }

    function testTransferFromFailsForInsufficientAllowance() public {

        token.transfer(alice,500 ether);

        vm.prank(alice);

        token.approve(bob,100 ether);

        vm.prank(bob);
        
        vm.expectRevert("Allowance exceeded");

        token.transferFrom(alice,charlie,150 ether);

    }

    function testTransferFromFailsForInsufficientBalance() public {

        token.transfer(alice,100 ether);

        vm.prank(alice);

        token.approve(bob,500 ether);

        vm.prank(bob);
        
        vm.expectRevert("Insufficient balance");

        token.transferFrom(alice,charlie,200 ether);

    }


    function testTransferFromEmitsEvent() public {

        token.transfer(alice,500 ether);

        vm.prank(alice);

        token.approve(bob,200 ether);

        vm.prank(bob);

        vm.expectEmit();

        emit Transfer(alice,charlie,150 ether);
            
        token.transferFrom(alice,charlie,150 ether);
    }


    // mint test

    function testMintSuccess() public {

        token.mint(alice,100 ether);

        assertEq(token.balanceOf(alice),100 ether);

        assertEq(token.totalSupply(),1100 ether);

    }

    function testMintFailsIfCallerIsNotOwner() public {

        vm.prank(alice);

        vm.expectRevert("Permission denied");

        token.mint(bob,100 ether);

    }

    function testMintEmitsTransferEvent() public {

        vm.expectEmit();

        emit Transfer(address(0),alice,100 ether);

        token.mint(alice,100 ether);
    
    }

    function testMintFailsForZeroAddress() public {

        vm.expectRevert("invalid address");

        token.mint(address(0),100 ether);
    
    }


    function testFuzzMint(uint256 amount) public {
        
        amount = bound(amount,1,1_000_000 ether);


        token.mint(alice,amount);

        assertEq(token.balanceOf(alice),amount);

        assertEq(token.totalSupply(),1000 ether +amount);
    }


    // burn test

    function testBurnSuccess() public {
        
        token.transfer(alice,100 ether);

        vm.prank(alice);

        token.burn(100 ether);

        assertEq(token.balanceOf(alice),0 ether);

        assertEq(token.totalSupply(),900 ether);

    }

    function testBurnFailsForInsufficientBalance() public {

        token.transfer(alice,100 ether);

        vm.prank(alice);

        vm.expectRevert("Insufficient balance");

        token.burn(200 ether);

    }

    function testBurnEmitsTransferEvent() public {

        
        token.transfer(alice,100 ether);
        vm.prank(alice);
        
        vm.expectEmit();

        emit Transfer(alice,address(0),100 ether);

        token.burn(100 ether);
    
    }


    


}



