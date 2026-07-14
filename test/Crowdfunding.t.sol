// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/Crowdfunding.sol";


contract CrowdfundingTest is Test {
    Crowdfunding crowdfunding;

    event CampaignCreated(uint256 indexed campaignId,address indexed creator,string title,uint256 goal,uint256 deadline);

    event DonationReceived(uint256 indexed campaignId,address indexed donor,uint256 amount);

    address alice = address(1);
    address bob = address(2);


    function setUp() public {
        crowdfunding = new Crowdfunding();
    }


    // testCreateCampaignSuccess

    function testCreateCampaignSuccess() public {

        uint256 campaignId =crowdfunding.createCampaign("AI Robot","Build an AI robot",100 ether,30 days);

        (
        address creator,
        string memory title,
        string memory description,
        uint256 goal,
        uint256 deadline,
        uint256 amountRaised,
        bool claimed
        ) = crowdfunding.campaigns(0);

        assertEq(campaignId, 0);
        assertEq(creator, address(this));
        assertEq(title, "AI Robot");
        assertEq(description, "Build an AI robot");
        assertEq(goal, 100 ether);
        assertEq(amountRaised, 0);
        assertEq(claimed, false);
        assertEq(crowdfunding.campaignCount(), 1);



    }

    // test deadline

    function testDeadlineIsCorrect() public {

        vm.warp(1000);

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
        );

        (
            ,
            ,
            ,
            ,
            uint256 deadline,
            ,
            
        ) = crowdfunding.campaigns(0);

        assertEq(deadline, 1000 + 30 days);
    }

    // test CreateCampaign revert

    function testCreateCampaignFailsForZeroGoal() public {
        vm.expectRevert("Invalid goal");

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            0,
            30 days
        );
    }

    function testCreateCampaignFailsForEmptyTitle() public {
        vm.expectRevert("Title required");

        crowdfunding.createCampaign(
            "",
            "Build an AI robot",
            100 ether,
            30 days
        );
    }

    function testCreateCampaignFailsForZeroDuration() public {
        vm.expectRevert("Invalid duration");

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            0 days
        );
    }

     // test CreateCampaign event

    function testCreateCampaignEmitsEvent() public {
        vm.warp(1000);
        vm.expectEmit();

        emit CampaignCreated(
            0,
            address(this),
            "AI Robot",
            100 ether,
            1000 + 30 days
            );


        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
            );

    }


    //testDonateSuccess

    function testDonateSuccess() public {

        crowdfunding.createCampaign(
        "AI Robot",
        "Build an AI robot",
        100 ether,
        30 days
        );

        crowdfunding.donate{value: 5 ether}(0);

        (
        ,
        ,
        ,
        ,
        ,
        uint256 amountRaised,
    
        ) = crowdfunding.campaigns(0);

        assertEq(amountRaised, 5 ether);

        assertEq(crowdfunding.donations(0, address(this)),5 ether);

        assertEq(address(crowdfunding).balance, 5 ether);

        assertEq(crowdfunding.campaignCount(), 1);

    }

    // testMultipleDonationsFromSameUser
    
    function testMultipleDonationsFromSameUser() public {

        crowdfunding.createCampaign(
        "AI Robot",
        "Build an AI robot",
        100 ether,
        30 days
        );

        crowdfunding.donate{value: 2 ether}(0);

        crowdfunding.donate{value: 3 ether}(0);


        (
        ,
        ,
        ,
        ,
        ,
        uint256 amountRaised,
    
        ) = crowdfunding.campaigns(0);

        assertEq(amountRaised, 5 ether);

        assertEq(crowdfunding.donations(0, address(this)),5 ether);

        assertEq(address(crowdfunding).balance, 5 ether);


    }


    // function testMultipleUsersDonate


    function testMultipleUsersDonate() public {

        crowdfunding.createCampaign(
        "AI Robot",
        "Build an AI robot",
        100 ether,
        30 days
        );


        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);

        vm.prank(alice);
        crowdfunding.donate{value: 2 ether}(0);

        vm.prank(bob);
        crowdfunding.donate{value: 3 ether}(0);


        (
        ,
        ,
        ,
        ,
        ,
        uint256 amountRaised,
    
        ) = crowdfunding.campaigns(0);

        assertEq(amountRaised, 5 ether);

        assertEq(crowdfunding.donations(0,alice),2 ether);

        assertEq(crowdfunding.donations(0,bob),3 ether);

        assertEq(address(crowdfunding).balance, 5 ether);

    }

    //testDonateFailsForInvalidCampaign

    function testDonateFailsForInvalidCampaign() public {
    vm.expectRevert("Invalid campaign");

    crowdfunding.donate{value: 1 ether}(0);
    }


    //testDonateFailsForZeroDonation

    function testDonateFailsForZeroDonation() public {

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
        );

        vm.expectRevert("Invalid donation");

        crowdfunding.donate{value: 0}(0);
    }

    // testDonateFailsAfterDeadline

    function testDonateFailsAfterDeadline() public {

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
        );

        vm.warp(block.timestamp + 31 days);

        vm.expectRevert("Campaign ended");

        crowdfunding.donate{value: 1 ether}(0);
    
    }


    //testDonateFailsWhenGoalAlreadyReached

    function testDonateFailsWhenGoalAlreadyReached() public {

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
        );

        crowdfunding.donate{value: 100 ether}(0);

        vm.expectRevert("Goal reached");

        crowdfunding.donate{value: 1 ether}(0);
    }


    //testDonateFailsWhenDonationExceedsGoal
    function testDonateFailsWhenDonationExceedsGoal() public {

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
        );

        crowdfunding.donate{value: 95 ether}(0);

        vm.expectRevert("Exceeds goal");

        crowdfunding.donate{value: 10 ether}(0);
    }


    //event testDonateEmitsEvent()


    function testDonateEmitsEvent() public {

        crowdfunding.createCampaign(
            "AI Robot",
            "Build an AI robot",
            100 ether,
            30 days
        );

        vm.expectEmit();

        emit DonationReceived(
            0,
            address(this),
            5 ether
        );

        crowdfunding.donate{value: 5 ether}(0);
    }














}