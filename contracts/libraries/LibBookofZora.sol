// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

library LibBookofZora {

    bytes32 constant LAYOUT_STORAGE_POSITION = keccak256("diamond.storage");

    struct Author { 
        address author_address;
        uint256 fid;
    }

    struct Chapter { 
        Author author;
        string title;
        string content_hash;
        bool submitted;
    }

    struct Book { 
        uint256 book_id;
        uint256 next_chapter_index;
        string title;
        string description;
        string cover_image_uri; 
        string completed_book_uri;
        Author[] authors;
        Chapter[] chapters;
        mapping(address => bool) is_author;
        mapping(address => uint256) assigned_chapter;
    } 

    struct Layout {
        address usdc_token;
        uint256 chapter_price;
        uint256 book_count;
        mapping(uint256 => Book) books;
        mapping(address => uint256[]) author_books;
        uint256 new_book_id;
    }

    function getLayoutStorage() internal pure returns (Layout storage ls) {
        bytes32 position = LAYOUT_STORAGE_POSITION  ;
        assembly {
            ls.slot := position
        }
    }
}