// =================================================================================================
//
//	Starling Framework
//	Copyright Gamua GmbH. All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package tests.display
{
    import flash.display3D.Context3DBlendFactor;

    import starling.display.BlendMode;
    import starling.display.Image;
    import starling.display.Quad;
    import starling.textures.Texture;
    import starling.unit.UnitTest;

    import utils.GoldenCanvas;
    import utils.createCheckerboardTexture;

    public class BlendModeTest extends UnitTest
    {
        public function testRegisterBlendMode():void
        {
            var name:String = "test";
            var srcFactor:String = Context3DBlendFactor.ONE_MINUS_SOURCE_ALPHA;
            var dstFactor:String = Context3DBlendFactor.DESTINATION_COLOR;

            BlendMode.register(name, srcFactor, dstFactor);

            assertEqual(srcFactor, BlendMode.get(name).sourceFactor);
            assertEqual(dstFactor, BlendMode.get(name).destinationFactor);
        }

        public function testGetAllBlendModes():void
        {
            var name:String = "test";
            var srcFactor:String = Context3DBlendFactor.ONE_MINUS_SOURCE_ALPHA;
            var dstFactor:String = Context3DBlendFactor.DESTINATION_COLOR;

            BlendMode.register(name, srcFactor, dstFactor);

            var modeFilter:Function = function(modeName:String):Function
            {
                return function(mode:BlendMode, ...args):Boolean {
                    return mode.name == modeName;
                };
            };

            var modes:Array = BlendMode.getAll();
            assertEqual(modes.filter(modeFilter("test")).length, 1);
            assertEqual(modes.filter(modeFilter("normal")).length, 1);
        }

        public function testRendering(onComplete:Function):void
        {
            var canvas:GoldenCanvas = new GoldenCanvas();
            var checkerboard:Texture = createCheckerboardTexture();
            var blendModes:Array = [BlendMode.NORMAL, BlendMode.ADD, BlendMode.MULTIPLY, BlendMode.SCREEN];

            var background:Image = new Image(checkerboard);
            background.width = canvas.canvasWidth;
            background.height = canvas.canvasHeight;
            canvas.addChild(background);

            for (var i:int = 0; i < blendModes.length; ++i)
            {
                var quad:Quad = new Quad(48, 48, 0x4080ff);
                quad.alpha = 0.7;
                quad.blendMode = blendModes[i];
                quad.x = 8 + (i % 2) * 64;
                quad.y = 8 + int(i / 2) * 64;
                canvas.addChild(quad);
            }

            assertMatchesGolden(canvas, "display/blend-modes", onComplete);
            checkerboard.dispose();
        }
    }
}