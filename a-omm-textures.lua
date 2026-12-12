
local function pixel_index_to_x_y(index, width, height)
    return (index - 1) % width, math.floor((index - 1) / width) % height
end

local function pixel_x_y_to_index(x, y, width)
    return 1 + (y * width + x)
end

local function compute_distance_to_edge(pixels, k, width, height, outlineRatio)
    local x0, y0 = pixel_index_to_x_y(k, width, height)
    local rangeMin = math.max(1, math.round(outlineRatio * width))
    local rangeMax = rangeMin + math.max(1, math.round(outlineRatio * width / 4))
    local dmin = 1000
    for dx = -rangeMax, rangeMax do
    for dy = -rangeMax, rangeMax do
        local x = x0 + dx
        local y = y0 + dy
        local a = 0
        if x >= 0 and x < width and y >= 0 and y < height then
            local p = pixels[pixel_x_y_to_index(x, y, width)]
            a = p.a
        end
        if a < 255 then
            local d = math.sqrt(dx^2 + dy^2)
            d = d + a / 255
            if d < dmin then
                dmin = d
            end
        end
    end
    end
    return relerp(dmin, rangeMin, rangeMax, 0, 1)
end

local function omm_texture_rescale_and_square(pixels, width, height, minSize)
    if width >= minSize and width == height then
        return pixels, width, height
    end
    local newPixels = {}
    local newSize = math.max(width, height, minSize)
    local newWidth, newHeight = newSize, newSize
    for index = 1, newWidth * newHeight do
        local x, y = pixel_index_to_x_y(index, newWidth, newHeight)
        x = math.floor(x * width / newWidth)
        y = math.floor(y * height / newHeight)
        newPixels[#newPixels+1] = table.copy(pixels[pixel_x_y_to_index(x, y, width)])
    end
    return newPixels, newWidth, newHeight
end

function omm_texture_load(name, pixels, width, height)
    local filename = name .. ".tex"
    local modFs = mod_fs_get() or mod_fs_create()
    local file = modFs:get_file(filename) or modFs:create_file(filename, false)
    file:set_text_mode(false)
    file:rewind()
    file:erase(file.size)
    file:write_integer(21, INT_TYPE_U8) -- TEXTURE_RAW
    file:write_integer(#name, INT_TYPE_U8)
    file:write_bytes(name)
    file:write_integer(0, INT_TYPE_U32) -- G_IM_FMT_RGBA
    file:write_integer(3, INT_TYPE_U32) -- G_IM_SIZ_32b
    file:write_integer(width, INT_TYPE_U32) -- width
    file:write_integer(height, INT_TYPE_U32) -- height
    file:write_integer(width * height * 4, INT_TYPE_U32) -- raw length
    for k = 1, width * height do
        file:write_integer(pixels[k].r, INT_TYPE_U8)
        file:write_integer(pixels[k].g, INT_TYPE_U8)
        file:write_integer(pixels[k].b, INT_TYPE_U8)
        file:write_integer(pixels[k].a, INT_TYPE_U8)
    end
    local textureInfo = get_texture_info(string.format(MOD_FS_URI_FORMAT, modFs.modPath, filename))
    modFs:delete_file(filename)
    return textureInfo
end

function omm_texture_create_outline(textureInfo, outlineRatio)
    local pixels, width, height = omm_texture_rescale_and_square(
        texture_to_lua_table(textureInfo.texture),
        textureInfo.width,
        textureInfo.height,
        16
    )
    for k = 1, width * height do
        if pixels[k].a < 255 then
            pixels[k].r = 255
            pixels[k].g = 255
            pixels[k].b = 255
        else
            local d = compute_distance_to_edge(pixels, k, width, height, outlineRatio)
            pixels[k].r = 255 * (1 - d)
            pixels[k].g = 255 * (1 - d)
            pixels[k].b = 255 * (1 - d)
        end
    end
    return omm_texture_load(textureInfo.name .. "_outline", pixels, width, height)
end
