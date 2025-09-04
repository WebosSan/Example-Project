import pear.sound.Sound;
import pear.math.Angle;
import pear.math.Vector2;
import sdl.Types;
import pear.display.BitmapData;
import pear.display.Bitmap;
import pear.core.Application;

typedef Entity = {
    instance:Bitmap,
    velocity:Vector2
}

class Main extends Application {
    var player:Entity;
    var ball:Entity;
    var scorePlayer:Int = 0;
    var scoreOpponent:Int = 0;
    var opponent:Entity;

    var sounds:Array<Sound> = [new Sound("assets/sounds/Hit3.wav"), new Sound("assets/sounds/Hit4.wav"), new Sound("assets/sounds/Hit5.wav")];
    
    override function onInit() {
        super.onInit();
        
        ball = {
            instance: new Bitmap(new BitmapData(25, 25)),
            velocity: new Vector2(350, 350)
        }
        resetBall();
        
        player = {
            instance: new Bitmap(new BitmapData(100, 25)),
            velocity: new Vector2(0, 0)
        }
        player.instance.x = width / 2 - player.instance.bitmapData.width / 2;
        player.instance.y = height - 45;
        
        opponent = {
            instance: new Bitmap(new BitmapData(100, 25)),
            velocity: new Vector2(0, 0)
        }
        opponent.instance.x = width / 2 - opponent.instance.bitmapData.width / 2;
        opponent.instance.y = 20;
    }
    
    function resetBall() {
        ball.instance.x = width / 2 - ball.instance.bitmapData.width / 2;
        ball.instance.y = height / 2 - ball.instance.bitmapData.height / 2;

        var dir:Int = if (Math.random() > 0.5) 1 else -1;
        
        ball.velocity.x = 350 * -dir;
        ball.velocity.y = 350 * dir;
    }
    
    override function onLoop(dt:Float) {
        super.onLoop(dt);

        ball.instance.rotation.z += Angle.toRadians(0.4 * dt) * Math.abs(ball.velocity.x);

        ball.instance.x += ball.velocity.x * dt;
        ball.instance.y += ball.velocity.y * dt;
        
        player.instance.x += player.velocity.x * dt;
        player.instance.y += player.velocity.y * dt;
        
        if (opponent.instance.x + opponent.instance.bitmapData.width / 2 < ball.instance.x + ball.instance.bitmapData.width / 2) {
            opponent.velocity.x = 300;
        } else {
            opponent.velocity.x = -300;
        }
        opponent.instance.x += opponent.velocity.x * dt;
        
        if (player.instance.x < 0) player.instance.x = 0;
        if (player.instance.x + player.instance.bitmapData.width > width) player.instance.x = width - player.instance.bitmapData.width;
        
        if (opponent.instance.x < 0) opponent.instance.x = 0;
        if (opponent.instance.x + opponent.instance.bitmapData.width > width) opponent.instance.x = width - opponent.instance.bitmapData.width;
        
        if (ball.instance.x <= 0) {
            ball.instance.x = 0;
            ball.velocity.x = -ball.velocity.x;
            sounds[Std.random(3)].play(true);
        } else if (ball.instance.x + ball.instance.bitmapData.width >= width) {
            ball.instance.x = width - ball.instance.bitmapData.width;
            ball.velocity.x = -ball.velocity.x;
            sounds[Std.random(3)].play(true);
        }
        
        if (ball.instance.y <= 0) {
            scorePlayer++;
            resetBall();
        }
        
        if (ball.instance.y + ball.instance.bitmapData.height >= height) {
            scoreOpponent++;
            resetBall();
        }
        
        if (ball.instance.y + ball.instance.bitmapData.height >= player.instance.y &&
            ball.instance.x + ball.instance.bitmapData.width >= player.instance.x &&
            ball.instance.x <= player.instance.x + player.instance.bitmapData.width &&
            ball.velocity.y > 0) {
            
            ball.instance.y = player.instance.y - ball.instance.bitmapData.height;
            ball.velocity.y = -ball.velocity.y;
            
            var hitPosition = (ball.instance.x + ball.instance.bitmapData.width / 2 - player.instance.x) / player.instance.bitmapData.width;
            ball.velocity.x += (hitPosition - 0.5) * 100;
            sounds[Std.random(3)].play(true);
        }
        
        if (ball.instance.y <= opponent.instance.y + opponent.instance.bitmapData.height &&
            ball.instance.x + ball.instance.bitmapData.width >= opponent.instance.x &&
            ball.instance.x <= opponent.instance.x + opponent.instance.bitmapData.width &&
            ball.velocity.y < 0) {
            
            ball.instance.y = opponent.instance.y + opponent.instance.bitmapData.height;
            ball.velocity.y = -ball.velocity.y;
            
            var hitPosition = (ball.instance.x + ball.instance.bitmapData.width / 2 - opponent.instance.x) / opponent.instance.bitmapData.width;
            ball.velocity.x += (hitPosition - 0.5) * 100; 
            sounds[Std.random(3)].play(true);
        }
        
        ball.instance.draw();
        player.instance.draw();
        opponent.instance.draw();
    }

    override function onEvent(event:SDLEvent) {
        super.onEvent(event);
        switch (event.ref.type){
            case KEYDOWN:
                var key:SDLScanCode = event.ref.key.keysym.scancode;
                switch (key){
                    case LEFT:
                        player.velocity.x = -400;
                    case RIGHT:
                        player.velocity.x = 400;
                    default:
                }
            default:
        }
    }

    override function onQuit() {
        super.onQuit();
        player.instance.dispose();
        ball.instance.dispose();
        opponent.instance.dispose();
    }
}