-- Make the book readable on small e-ink screens (480x800).

-- A table with more columns than this becomes one list per row.
local MAX_COLUMNS = 3

local function cell_inlines(cell)
  return pandoc.utils.blocks_to_inlines(cell.contents)
end

-- Wide tables do not fit the screen, and Send to Kindle can refuse to
-- reflow a book with large tables. Turn each row into a bold title (the
-- first cell) and a list of "Header: value" items for the other cells.
function Table(tbl)
  local head = tbl.head.rows[1]
  if not head or #head.cells <= MAX_COLUMNS then
    return nil
  end
  local headers = {}
  for i, cell in ipairs(head.cells) do
    headers[i] = cell_inlines(cell)
  end
  local blocks = {}
  for _, body in ipairs(tbl.bodies) do
    for _, row in ipairs(body.body) do
      local items = {}
      for i = 2, #row.cells do
        local item = pandoc.Inlines(headers[i])
        item:insert(pandoc.Str(":"))
        item:insert(pandoc.Space())
        item:extend(cell_inlines(row.cells[i]))
        table.insert(items, { pandoc.Plain(item) })
      end
      table.insert(blocks, pandoc.Para({ pandoc.Strong(cell_inlines(row.cells[1])) }))
      table.insert(blocks, pandoc.BulletList(items))
    end
  end
  return blocks
end

local function is_remote_image(inline)
  return inline.t == "Image" and inline.src:match("^https?://") ~= nil
end

-- Remote images are README badges (SVG from shields.io). They need the
-- network, and SVG stops Send to Kindle from reflowing the book.
function Image(image)
  if is_remote_image(image) then
    return {}
  end
end

-- The X4 cannot open links, so show where an external link goes.
-- A badge link is empty after Image ran on its contents.
function Link(link)
  if #link.content == 0 then
    return {}
  end
  for _, inline in ipairs(link.content) do
    if is_remote_image(inline) then
      return {}
    end
  end
  local host = link.target:match("^https?://([^/]+)")
  if not host or pandoc.utils.stringify(link.content):match("^https?://") then
    return nil
  end
  host = host:gsub("^www%.", "")
  return { link, pandoc.Space(), pandoc.Str("(" .. host .. ")") }
end
