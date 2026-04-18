CREATE TABLE font_class (
        id INT NOT NULL PRIMARY KEY GENERATED ALWAYS AS IDENTITY
    ,   name TEXT NOT NULL UNIQUE CHECK (name <> '')
    ,   definition TEXT NOT NULL DEFAULT ''
    ,   is_active BOOLEAN NOT NULL DEFAULT TRUE
);
INSERT INTO font_class(name) VALUES
        ("Serif")
    ,   ("Sans Serif")
    ,   ("Script")
    ,   ("Monospaced")
    ,   ("Display")
;

CREATE TABLE class_style (
        id INT NOT NULL PRIMARY KEY GENERATED ALWAYS AS IDENTITY
    ,   class_id INT NOT NULL REFERENES font_class(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   name TEXT NOT NULL UNIQUE CHECK (name <> '')
    ,   definition TEXT NOT NULL DEFAULT ''
    ,   is_active BOOLEAN NOT NULL DEFAULT TRUE
);
INSERT INTO class_style(class_id, name) VALUES
        (, "Old Style")
    ,   (, "Transitional")
    ,   (, "Modern")
    ,   (, "Slab Serif")
    ,   (, "Glyphic")
    ,   (, "Grotesque")
    ,   (, "Neo-Grotesque")
    ,   (, "Geometric")
    ,   (, "Humanistic")
    ,   (, "Formal")
    ,   (, "Casual")
    ,   (, "Calligraphic")
    ,   (, "Blackletter")
    ,   (, "Handwriting")
;

CREATE TABLE font ( --more accurate name would be font-family or typeface or typeface-family but font is shorter to type. 
        id INT NOT NULL PRIMARY KEY GENERATED ALWAYS AS IDENTITY
    ,   family TEXT NOT NULL UNIQUE CHECK (family <> '')
    ,   class_id INT NOT NULL REFERENCES font_class(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   class_style_id INT
    ,   description TEXT NOT NULL DEFAULT ''
    ,   is_open BOOLEAN NOT NULL --temp: this should reflect the actual license the font is published under, and business logic/views sort by open/freely usable fonts
    ,   is_active BOOLEAN NOT NULL DEFAULT TRUE
    ,   FOREIGN KEY (class_id, class_style_id) REFERENCES class_style(class_id, id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   UNIQUE (is_open, id)
);

CREATE TABLE use_case (
        id INT NOT NULL PRIMARY KEY GENERATED ALWAYS AS IDENTITY
    ,   name TEXT NOT NULL UNIQUE CHECK (name <> '')
    ,   description TEXT NOT NULL DEFAULT ''
    ,   is_active BOOLEAN NOT NULL DEFAULT TRUE
);
INSERT INTO use_case(name) VALUES
        ("Headline")
    ,   ("Body")
;

CREATE TABLE font_use_case (
        font_id INT NOT NULL REFERENCES font(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   use_case_id INT NOT NULL REFERENCES use_case(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   PRIMARY KEY (use_case_id, font_id)
);

/*
    this should not be restricted to open.
    It should be any font, and a view used to find open fonts.
    But, this is the primary purpose
*/
CREATE TABLE alternate_font (
        replaced_font_id INT NOT NULL REFERENCES font(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   alternate_font_id INT NOT NULL
    ,   alternate_is_open BOOLEAN CHECK (alternate_is_open IS TRUE)
    ,   PRIMARY KEY (replace_font_id, alternate_font_id)
    ,   FOREIGN KEY (alternate_is_open, alternate_font_id) REFERENCES font(is_open, id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   CHECK (replaced_font_id <> alternate_font_id)
);

CREATE TABLE similar_font (
        font_id_1 INT NOT NULL REFERENCES font(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   font_id_2 INT NOT NULL REFERENCES font(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   least_id INT GENERATED ALWAYS AS (LEAST(font_id_1, font_id_2)) STORED
    ,   greatest_id INT GENERATED ALWAYS AS (GREATEST(font_id_1, font_id_2)) STORED
    ,   PRIMARY KEY (least_id, greatest_id)
    ,   UNIQUE (greatest_id, least_id)
    ,   CHECK (font_id_1 <> font_id_2)
);

CREATE TABLE font_pair (
        headline_id INT NOT NULL REFERENCES font(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   body_id INT NOT NULL REFERENCES font(id) ON UPDATE CASCADE ON DELETE CASCADE
    ,   comments TEXT NOT NULL DEFAULT ''
    ,   PRIMARY KEY (headline_id, body_id)
    ,   UNIQUE (body_id, headline_id)
);