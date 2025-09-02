// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;
import "../libraries/LibBookofZora.sol";
import "@solidstate/contracts/access/ownable/Ownable.sol";

contract BookDataFacet is Ownable {
    function fetch_book_chapters(uint256 book_id) external view returns (LibBookofZora.Chapter[] memory) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        LibBookofZora.Book storage book = ls.books[book_id];
        require(book.book_id == book_id, "Book does not exist");
        return book.chapters;
    }

    function fetch_book_authors(uint256 book_id) external view returns (LibBookofZora.Author[] memory) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        LibBookofZora.Book storage book = ls.books[book_id];
        require(book.book_id == book_id, "Book does not exist");
        return book.authors;
    }

    function fetch_author_books(address author) external view returns (uint256[] memory) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        return ls.author_books[author];
    }

    function is_author(uint256 book_id, address author) external view returns(bool purchased) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        purchased = ls.books[book_id].is_author[author];
    }

    struct BookSettings { 
        address usdc_token;
        uint256 chapter_price;
        uint256 book_count;
    }

    function fetch_settings() external view returns (BookSettings memory book_settings) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        book_settings.usdc_token = ls.usdc_token;
        book_settings.chapter_price = ls.chapter_price;
        book_settings.book_count = ls.book_count;
    }

    struct BookDataResponse {
        uint256 id;
        uint256 next_chapter_index;
        string title;
        string description;
        string cover_image_uri;
        string completed_book_uri;
    }

    function fetch_book_data(uint256 book_id) external view returns (BookDataResponse memory book_data) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        LibBookofZora.Book storage book = ls.books[book_id];
        require(book.book_id == book_id, "Book does not exist");
        book_data.id = book.book_id;
        book_data.next_chapter_index = book.next_chapter_index;
        book_data.title = book.title;
        book_data.description = book.description;
        book_data.cover_image_uri = book.cover_image_uri;
        book_data.completed_book_uri = book.completed_book_uri;
    }

    function fetch_current_book() external view returns(uint256 book_id) { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        if (ls.new_book_id == 0) { 
            return 0;
        }
        book_id = ls.new_book_id - 1;
    }

    function set_chapter_price(uint256 new_price) external onlyOwner { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        ls.chapter_price = new_price;
    }

    function set_usdc_token(address new_usdc) external onlyOwner { 
        LibBookofZora.Layout storage ls = LibBookofZora.getLayoutStorage();
        ls.usdc_token = new_usdc;
    }   
}   
