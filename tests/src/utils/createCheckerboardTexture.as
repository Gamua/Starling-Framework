// =================================================================================================
//
//	Starling Framework
//	Copyright Gamua GmbH. All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package utils
{
    import flash.display.BitmapData;
    import flash.geom.Rectangle;

    import starling.textures.Texture;

    /** Creates a colorful 32x32 checkerboard with 8x8 cells. */
    public function createCheckerboardTexture():Texture
    {
        var bitmap:BitmapData = new BitmapData(32, 32, false, 0xffffff);
        var colors:Array = [0xe04040, 0x40c040, 0x4040e0, 0xe0c040];

        for (var y:int = 0; y < 4; ++y)
            for (var x:int = 0; x < 4; ++x)
                bitmap.fillRect(new Rectangle(x * 8, y * 8, 8, 8),
                    (x + y) % 2 ? 0xffffff : colors[(x + 2 * y) % 4]);

        return Texture.fromBitmapData(bitmap, false);
    }
}
