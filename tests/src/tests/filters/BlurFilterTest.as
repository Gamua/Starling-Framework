// =================================================================================================
//
//	Starling Framework
//	Copyright Gamua GmbH. All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package tests.filters
{
    import starling.display.Image;
    import starling.filters.BlurFilter;
    import starling.textures.Texture;
    import starling.unit.UnitTest;

    import utils.GoldenCanvas;
    import utils.createCheckerboardTexture;

    public class BlurFilterTest extends UnitTest
    {
        public function testRendering(onComplete:Function):void
        {
            var canvas:GoldenCanvas = new GoldenCanvas();
            var checkerboard:Texture = createCheckerboardTexture();
            var filter:BlurFilter = new BlurFilter(2, 2);

            var image:Image = new Image(checkerboard);
            image.scale = 2;
            image.x = image.y = 32;
            image.filter = filter;
            canvas.addChild(image);

            assertMatchesGolden(canvas, "filters/blur", onComplete);
            filter.dispose();
            checkerboard.dispose();
        }
    }
}
