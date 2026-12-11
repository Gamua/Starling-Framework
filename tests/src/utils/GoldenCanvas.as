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
    import starling.display.Quad;
    import starling.display.Sprite;

    /** A container with an opaque background, so that the rendered area does not depend on the
     *  bounds of its content (filters may draw outside of them). Like 'stageWidth' and
     *  'stageHeight' on the stage, 'canvasWidth' and 'canvasHeight' return the size of that
     *  area, while 'width' and 'height' measure the content. */
    public class GoldenCanvas extends Sprite
    {
        private var _canvasWidth:int;
        private var _canvasHeight:int;

        public function GoldenCanvas(width:int=128, height:int=128)
        {
            _canvasWidth = width;
            _canvasHeight = height;
            addChild(new Quad(width, height, 0x303030));
        }

        public function get canvasWidth():int { return _canvasWidth; }
        public function get canvasHeight():int { return _canvasHeight; }
    }
}
