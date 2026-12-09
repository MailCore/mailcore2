import Foundation
import MailCore2

// Construct the protocol APIs without contacting servers. This also checks
// that the Objective-C registration code links from the source package.
let sessions: [NSObject] = [
    MCOIMAPSession(), MCOPOPSession(), MCOSMTPSession(), MCONNTPSession(),
    MCOJMAPSession(), MCOActiveSyncSession(),
]
precondition(sessions.count == 6)

// Parsing and rendering exercise libetpan, charset detection, ctemplate, tidy,
// and the SDK's libxml2 through the public Swift module.
let message = "From: sender@example.com\r\nTo: recipient@example.com\r\n"
    + "Subject: Source package\r\nMIME-Version: 1.0\r\n"
    + "Content-Type: text/html; charset=utf-8\r\n\r\n<p>Hello from source.</p>\r\n"
let parser = MCOMessageParser(data: Data(message.utf8))!
precondition(parser.header.subject == "Source package")
precondition(parser.plainTextBodyRendering().contains("Hello from source."))
precondition(parser.htmlBodyRendering().contains("Hello from source."))
print("MailCore2 source package: import, linking, protocol APIs, parsing, and rendering passed")
