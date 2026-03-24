// SPDX-License-Identifier: LGPL-3.0-only

pragma solidity 0.8.34;

contract ToDoList {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    struct Task {
        string name;
        bool complete;
    }

    mapping(address => Task[]) public userTasks;

    //modifiers
    modifier taskExists(uint index_) {
        if (index_ > userTasks[msg.sender].length) revert("Task not exists!!");
        _;
    }

    modifier onlyOwner() {
        require(owner == msg.sender, "Not the contract owner!!");
        _;
    }

    //events
    event TaskCreated(address indexed user, string name);
    event TaskStatusChanged(address indexed user, uint index_, bool completed);
    event TaskRenamed(address indexed user, uint index_, string newName);
    event TaskRemoved(address indexed user, uint index_);

    //function external
    //add a new task
    function saveTask(string memory name_) public {
        Task memory newTask = Task(name_, false);
        userTasks[msg.sender].push(newTask);

        emit TaskCreated(msg.sender, name_);
    }

    //mark as completed
    function markCompleted(uint index_) public taskExists(index_) {
        //validate that index_ is valid
        //require(index_ < userTasks[msg.sender].length, "Task not exists!!");
        //use storage to have a real reference to Blockchain
        Task storage myTask = userTasks[msg.sender][index_];
        //update to complete
        myTask.complete = true;

        emit TaskStatusChanged(msg.sender, index_, true);
    }

    //returns the uncompleted tasks by user
    function unCompleted() public view onlyOwner returns (Task[] memory) {
        return listUncompleted();
    }

    //return all tasks by user
    function all() public view returns (Task[] memory) {
        return userTasks[msg.sender];
    }

    //delete an element
    function remove(uint index_) public taskExists(index_) {
        Task[] storage tasks = userTasks[msg.sender];
        /* to preserve the order but gas consuming high
        for (uint i = index_; i < tasks.length-1; i++) {
            tasks[i] = tasks[i+1];
        }
        tasks.pop();
        */
        //swap and pop gas optimization
        tasks[index_] = tasks[tasks.length - 1];
        tasks.pop();

        emit TaskRemoved(msg.sender, index_);
    }

    //function update name of a task
    function rename(
        uint index_,
        string memory newName
    ) public taskExists(index_) {
        Task storage myTask = userTasks[msg.sender][index_];
        myTask.name = newName;

        emit TaskRenamed(msg.sender, index_, newName);
    }

    //function internal
    // returns uncompleted task by user, this is only academical propouse
    //because interating loops over dynamic arrays can become expensive if the list gets very long
    function listUncompleted() internal view returns (Task[] memory) {
        uint64 count = 0;

        Task[] storage tasks = userTasks[msg.sender];
        //count uncomplete tasks
        for (uint i = 0; i < tasks.length; i++) {
            if (!tasks[i].complete) {
                count++;
            }
        }

        //created a fixed list of tasks
        Task[] memory results = new Task[](count);
        uint index = 0;
        for (uint i = 0; i < tasks.length; i++) {
            if (!tasks[i].complete) {
                results[index] = tasks[i];
                index++;
            }
        }

        return results;
    }
}
