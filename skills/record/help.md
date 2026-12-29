RECORD
  These commands print or copy the path of, print, or open the most recent
  principal record, open or print any record by name, open or print the last
  record or text worked on, and copy the body of either to the clipboard.

  /record                          Print the record's path
  /record copy                     Copy the record's path to the clipboard
  /record print                    Print the record's contents
  /record open                     Open the record in its default application
  /open <record>                   Open the record named in its default
                                   application. <record>: its row in the
                                   last list, as i3 or pB, a file name
                                   prefix, a path, or words from its title
  /open                            Open the last record or the last text
                                   worked on, whichever is more recent
  /print <record>                  Print the record named. <record>: as
                                   for /open
  /print                           Print the last record or the last text
                                   worked on, whichever is more recent
  /clip <record>                   Copy only the body of the record named
                                   to the clipboard. <record>: as for /open
  /clip                            Copy only the body of the last record or
                                   the last text worked on, whichever is
                                   more recent, as an email draft without
                                   its addressing or subject
  /record help                     Print this command's help
