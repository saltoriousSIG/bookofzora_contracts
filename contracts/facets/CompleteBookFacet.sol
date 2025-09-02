// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;
import "../libraries/LibBookofZora.sol";
import "@solidstate/contracts/access/ownable/Ownable.sol";

contract CompleteBookFacet is Ownable { 
    function complete_book(uint256 book_id, string calldata completed_book_uri) external onlyOwner { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        LibBookofZora.Book storage book = ls.books[book_id];
        require(book.book_id == book_id, "Book does not exist");
        book.completed_book_uri = completed_book_uri;
    }   
}