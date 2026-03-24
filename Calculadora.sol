// SPDX-License-Identifier: LGPL-3.0-only

pragma solidity 0.8.24;

contract Calculadora {

    //variables
    uint256 public resultado = 10;

    //modificadores
    modifier checkNumber (uint256 num_ ){
        if (num_ == 0) revert();
        _;
    }

    //eventos
    event Addition (uint256 number1, uint256 number2, uint256 resultado);
    event Substraction (uint256 number1, uint256 number2, uint256 resultado);


    //fucniones externas
    //function nombre args visibility modifiers returns  
    function addition (uint256 num1_, uint256 num2_) public returns (uint256 resultado_) {
        resultado_ = num1_ + num2_;
        emit Addition(num1_, num2_, resultado);
    }

    function substraction (uint256 num1_, uint256 num2_) public returns (uint256 resultado_) {
        resultado_ = substraction_logic(num1_, num2_);
        emit Substraction(num1_, num2_, resultado);
    } 

    function multiplier (uint256 num_) public {
        resultado = resultado * num_;
    }

    function division (uint256 num_ ) public checkNumber(num_) {
        resultado = resultado / num_;
    }

    //funciones internas
    function substraction_logic(uint256 num1_, uint256 num2_) internal pure returns (uint256 resultado_) {
        resultado_ = num1_ - num2_;
    }

}