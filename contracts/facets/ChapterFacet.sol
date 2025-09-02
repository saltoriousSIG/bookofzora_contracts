// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;
import "../libraries/LibBookofZora.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@solidstate/contracts/access/ownable/Ownable.sol";

contract ChapterFacet is Ownable {
    event ChapterSubmitted(address indexed sender, string indexed content_hash);

    function purchase_chapter(uint256 book_id, uint256 author_fid) external {
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        LibBookofZora.Book storage book = ls.books[book_id];
        require(book.book_id == book_id, "Book does not exist");
        require(!book.is_author[msg.sender], "Chapter already purchased by user");
        IERC20(ls.usdc_token).transferFrom(msg.sender, owner(), ls.chapter_price);

        book.is_author[msg.sender] = true;
        LibBookofZora.Author memory author = LibBookofZora.Author({
            author_address: msg.sender,
            fid: author_fid
        });
        LibBookofZora.Chapter memory chapter = LibBookofZora.Chapter(
            author,
            "",
            "",
            false
        );
        book.chapters.push(chapter);
        book.assigned_chapter[msg.sender] = book.chapters.length - 1;
    }

    function submit_chapter(uint256 book_id, string calldata title, string calldata content_hash) external {
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        LibBookofZora.Book storage book = ls.books[book_id];
        require(book.book_id == book_id, "Book does not exist");
        require(book.is_author[msg.sender], "User is not an author of this book");
        uint256 chapter_index = book.assigned_chapter[msg.sender];
        
        LibBookofZora.Chapter storage chapter = book.chapters[chapter_index];   
        require(!chapter.submitted, "beat already submitted");

        book.authors.push(chapter.author);
        chapter.title = title;
        chapter.content_hash = content_hash;
        chapter.submitted = true;

        emit ChapterSubmitted(msg.sender, content_hash);
    }
}
