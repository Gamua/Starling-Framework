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
    import starling.display.Quad;
    import starling.display.Sprite;
    import starling.events.EnterFrameEvent;
    import starling.events.Event;
    import starling.filters.ColorMatrixFilter;
    import starling.filters.FragmentFilter;
    import starling.unit.UnitTest;

    import utils.GoldenFixture;

    public class FragmentFilterTest extends UnitTest
    {
        private var _fixture:GoldenFixture;

        override public function setUp():void
        {
            super.setUp();
            _fixture = new GoldenFixture();
        }

        override public function tearDown():void
        {
            _fixture.dispose();
            super.tearDown();
        }

        public function testEnterFrameEvent():void
        {
            var eventCount:int = 0;
            var event:EnterFrameEvent = new EnterFrameEvent(Event.ENTER_FRAME, 0.1);
            var filter:FragmentFilter = new FragmentFilter();
            var sprite:Sprite = new Sprite();
            var sprite2:Sprite = new Sprite();

            filter.addEventListener(Event.ENTER_FRAME, onEvent);
            sprite.dispatchEvent(event);
            assertEqual(0, eventCount);

            sprite.filter = filter;
            sprite.dispatchEvent(event);
            assertEqual(1, eventCount);

            sprite.dispatchEvent(event);
            assertEqual(2, eventCount);

            sprite2.filter = filter;
            sprite.dispatchEvent(event);
            assertEqual(2, eventCount);

            sprite.filter = filter;
            sprite.dispatchEvent(event);
            assertEqual(3, eventCount);

            filter.removeEventListener(Event.ENTER_FRAME, onEvent);
            sprite.dispatchEvent(event);
            assertEqual(3, eventCount);

            function onEvent(event:EnterFrameEvent):void
            {
                ++eventCount;
            }
        }

        public function testClipRectMaskOverFilteredObject(onComplete:Function):void
        {
            var canvas:Sprite = _fixture.createCanvas();

            var filter:ColorMatrixFilter = new ColorMatrixFilter();
            filter.adjustHue(0.5);

            // drawing the last pass directly to the back buffer must restore the clipRect
            filter.alwaysDrawToBackBuffer = true;

            var image:Image = new Image(_fixture.checkerboardTexture);
            image.scale = 3;
            image.x = image.y = 16;
            image.filter = filter;

            // an axis-aligned, untextured quad is applied as clipRect instead of stencil mask
            var content:Sprite = new Sprite();
            content.addChild(image);
            content.mask = new Quad(64, 40);
            content.mask.x = 24;
            content.mask.y = 56;
            canvas.addChild(content);

            assertMatchesGolden(canvas, "filters/clip-rect-mask", onComplete);
            filter.dispose();
        }
    }
}
