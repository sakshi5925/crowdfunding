// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract Crowdfunding {

    struct Campaign {
        address creator;
        string title;
        string description;
        uint256 goal;
        uint256 deadline;
        uint256 amountRaised;
        bool claimed;

    }

    mapping(uint256 => Campaign) public campaigns;

    mapping(uint256 => mapping(address => uint256)) public donations;

    uint256 public campaignCount;

    //events

    event CampaignCreated( uint256 indexed campaignId,address indexed creator,string title,uint256 goal,uint256 deadline);

    event DonationReceived(uint256 indexed campaignId,address indexed donor,uint256 amount);

    //createCampaign

    function createCampaign( string memory title,string memory description,uint256 goal,uint256 duration) public returns (uint256 campaignId){
    
        require(goal > 0, "Invalid goal");

        require(duration > 0, "Invalid duration");

        require(bytes(title).length > 0, "Title required");

        uint256 deadline = block.timestamp + duration;

        campaignId = campaignCount;

        Campaign storage campaign = campaigns[campaignId];

        campaign.creator = msg.sender;
        campaign.title = title;
        campaign.description = description;
        campaign.goal = goal;
        campaign.deadline = deadline;
        campaign.amountRaised = 0;
        campaign.claimed = false;


        emit CampaignCreated(campaignId, msg.sender,title,goal,deadline);

        campaignCount++;

        return campaignId;
    
    }



    // donate

    function donate(uint256 campaignId) public payable {

        require(campaignId < campaignCount, "Invalid campaign");

        require(msg.value > 0, "Invalid donation");

        Campaign storage campaign = campaigns[campaignId];

        require(block.timestamp < campaign.deadline, "Campaign ended");

        require(campaign.amountRaised < campaign.goal, "Goal reached");

        require(campaign.amountRaised + msg.value <= campaign.goal,"Exceeds goal");

        campaign.amountRaised += msg.value;

        donations[campaignId][msg.sender] += msg.value;

        emit DonationReceived(campaignId, msg.sender, msg.value);


    }   

    
}