// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract GovernanceToken {

    address public owner;
    string public name; 
    string public symbol;
    uint8 public decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) private balances;
    mapping(address => mapping(address => uint256)) private allowances;
    
    event Transfer(
        address indexed from,
        address indexed to,
        uint256 amount
    );

    event Approval(
        address indexed owner,
        address indexed spender,
        uint256 amount
    );


    //modifiers

    modifier onlyOwner() {
    require(msg.sender == owner,"Permission denied");
    _;
}

    //constructor

    constructor(
    string memory _name,
    string memory _symbol,
    uint256 _initialSupply
) {
    owner = msg.sender;
    name = _name;
    symbol = _symbol;
    uint256 supply = _initialSupply * 10 ** decimals;

    totalSupply = supply;
    balances[msg.sender] = supply;

    emit Transfer(address(0), msg.sender, supply);
}
   

    // check balance

    function balanceOf(address account)
    public
    view
    returns (uint256)
{
    return balances[account];
}


    // Transfer

    function transfer(
    address to,
    uint256 amount
)
    public
    returns(bool)
{
    require(balances[msg.sender]>=amount,"Insufficient balance");
    require(to!=address(0),"invalid address");
    balances[msg.sender]-=amount;
    balances[to]+=amount;
    emit Transfer(msg.sender,to,amount);
    return true;

}

    // Approve

    function approve(address spender, uint256 amount)
    public
    returns(bool)
    {
        require(spender!=address(0),"invalid address");
        allowances[msg.sender][spender]=amount;
        emit Approval(msg.sender, spender, amount);
        return true;

    }

    function allowance(
    address tokenOwner,
    address spender
)
    public
    view
    returns(uint256)
{   
    
    return allowances[tokenOwner][spender];
    
}

    // TransferFrom

    function transferFrom(
    address from,
    address to,
    uint256 amount
)
    public
    returns (bool)
{
    require(
        balances[from] >= amount,
        "Insufficient balance"
    );

    require(
        allowances[from][msg.sender] >= amount,
        "Allowance exceeded"
    );

    require(
        to != address(0),
        "Invalid address"
    );

    balances[from] -= amount;
    balances[to] += amount;

    allowances[from][msg.sender] -= amount;

    emit Transfer(from, to, amount);

    return true;
}


    // Mint

    function mint(
    address to,
    uint256 amount
)
    public
    onlyOwner
{   
    require(to!=address(0),"invalid address");
    totalSupply+=amount;
    balances[to]+=amount;

    emit Transfer(address(0), to, amount);
    
}


   // Burn

    function burn(uint256 amount)
    public
{
   require(
        balances[msg.sender] >= amount,
        "Insufficient balance"
    );

    balances[msg.sender]-=amount;
    totalSupply-=amount;

    emit Transfer(msg.sender,address(0), amount);
}


}