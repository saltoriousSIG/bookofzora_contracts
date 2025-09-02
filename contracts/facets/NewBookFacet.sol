// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;
import "@solidstate/contracts/access/ownable/Ownable.sol";
import "../libraries/LibBookofZora.sol";


contract NewBookFacet is Ownable {
    function new_book(string calldata title, string calldata cover_image_uri, string calldata description) external onlyOwner { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        uint256 book_id = ls.new_book_id;
        LibBookofZora.Book storage newBook = ls.books[book_id];
        newBook.book_id = book_id;
        newBook.title = title;
        newBook.description = description;
        newBook.cover_image_uri = cover_image_uri;
        ls.book_count += 1;
        ls.new_book_id += 1;
    }
}  