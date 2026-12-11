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
    import starling.filters.ColorMatrixFilter;
    import starling.textures.Texture;
    import starling.unit.UnitTest;

    import utils.GoldenCanvas;
    import utils.createCheckerboardTexture;

    public class ColorMatrixFilterTest extends UnitTest
    {
        public function testRendering(onComplete:Function):void
        {
            var canvas:GoldenCanvas = new GoldenCanvas();
            var checkerboard:Texture = createCheckerboardTexture();

            var filter:ColorMatrixFilter = new ColorMatrixFilter();
            filter.adjustHue(0.5);
            filter.adjustContrast(0.3);

            var image:Image = new Image(checkerboard);
            image.width = canvas.canvasWidth;
            image.height = canvas.canvasHeight;
            image.filter = filter;
            canvas.addChild(image);

            assertMatchesGolden(canvas, "filters/color-matrix", onComplete);
            filter.dispose();
            checkerboard.dispose();
        }
    }
}
