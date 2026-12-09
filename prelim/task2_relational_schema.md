Relational Schema — Neighborhood Tool Library
storage_location(location_code, description)

member(member_id, member_name, phone, join_date)

certification(cert_id, cert_name)

tool(tool_id, tool_name, category, purchase_date, location_code [FK])

borrowing(borrow_id, member_id [FK], tool_id [FK], borrow_date, return_date)

member_certification(member_id [FK], cert_id [FK], completion_date)

tool_requirement(tool_id [FK], cert_id [FK])