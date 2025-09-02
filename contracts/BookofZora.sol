// SPDX-License-Identifier: GPL-3.0

/**
 _________  ___  ___  _______           ________  ________  ________  ___  __            ________  ________      ________  ________  ________  ________     
|\___   ___\\  \|\  \|\  ___ \         |\   __  \|\   __  \|\   __  \|\  \|\  \         |\   __  \|\  _____\    |\_____  \|\   __  \|\   __  \|\   __  \    
\|___ \  \_\ \  \\\  \ \   __/|        \ \  \|\ /\ \  \|\  \ \  \|\  \ \  \/  /|_       \ \  \|\  \ \  \__/      \|___/  /\ \  \|\  \ \  \|\  \ \  \|\  \   
     \ \  \ \ \   __  \ \  \_|/__       \ \   __  \ \  \\\  \ \  \\\  \ \   ___  \       \ \  \\\  \ \   __\         /  / /\ \  \\\  \ \   _  _\ \   __  \  
      \ \  \ \ \  \ \  \ \  \_|\ \       \ \  \|\  \ \  \\\  \ \  \\\  \ \  \\ \  \       \ \  \\\  \ \  \_|        /  /_/__\ \  \\\  \ \  \\  \\ \  \ \  \ 
       \ \__\ \ \__\ \__\ \_______\       \ \_______\ \_______\ \_______\ \__\\ \__\       \ \_______\ \__\        |\________\ \_______\ \__\\ _\\ \__\ \__\
        \|__|  \|__|\|__|\|_______|        \|_______|\|_______|\|_______|\|__| \|__|        \|_______|\|__|         \|_______|\|_______|\|__|\|__|\|__|\|__|
                                                                                                                                                            
 */

pragma solidity >=0.8.2 <0.9.0;
import "./libraries/LibBookofZora.sol";
import "@solidstate/contracts/proxy/diamond/SolidStateDiamond.sol";

contract BookofZora is SolidStateDiamond {
    struct ConstructorParms { 
        address usdc_token;
        uint256 chapter_price;
    }
    
    constructor(ConstructorParms memory params) {
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        ls.usdc_token = params.usdc_token;
        ls.chapter_price = params.chapter_price;
    }
}