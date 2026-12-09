DROP TABLE IF EXISTS borrowing;
DROP TABLE IF EXISTS tool;
DROP TABLE IF EXISTS member;
DROP TABLE IF EXISTS storage_location;

CREATE TABLE storage_location (
    location_code VARCHAR(10) NOT NULL,
    description VARCHAR(255) NOT NULL,
    CONSTRAINT pk_storage_location PRIMARY KEY (location_code)
);

CREATE TABLE member (
    member_id INT AUTO_INCREMENT NOT NULL,
    name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    membership_start_date DATE NOT NULL,
    CONSTRAINT pk_member PRIMARY KEY (member_id)
);

CREATE TABLE tool (
    tool_id INT AUTO_INCREMENT NOT NULL,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    purchase_date DATE NOT NULL,
    location_code VARCHAR(10) NOT NULL,
    CONSTRAINT pk_tool PRIMARY KEY (tool_id),
    CONSTRAINT fk_tool_storage_location FOREIGN KEY (location_code)
        REFERENCES storage_location (location_code)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE borrowing (
    borrow_id INT AUTO_INCREMENT NOT NULL,
    member_id INT NOT NULL,
    tool_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    return_date DATE NULL,
    CONSTRAINT pk_borrowing PRIMARY KEY (borrow_id),
    CONSTRAINT fk_borrowing_member FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_borrowing_tool FOREIGN KEY (tool_id)
        REFERENCES tool (tool_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);