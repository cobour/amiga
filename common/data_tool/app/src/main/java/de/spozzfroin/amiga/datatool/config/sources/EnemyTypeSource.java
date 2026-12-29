package de.spozzfroin.amiga.datatool.config.sources;

import java.io.ByteArrayOutputStream;
import java.io.OutputStream;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;

import de.spozzfroin.amiga.datatool.config.Config;
import de.spozzfroin.amiga.datatool.config.IndexEntry;
import de.spozzfroin.amiga.datatool.config.TargetFile;
import de.spozzfroin.amiga.datatool.util.BinaryValueConverter;

class EnemyTypeSource extends AbstractSource {

	private static final BinaryValueConverter BINARY_VALUE_CONVERTER = BinaryValueConverter.getInstance();

	// id must match EnemyLayer*
	enum EnemyTypeLayer {
		AIR(0), GROUND(1);

		final int id;

		private EnemyTypeLayer(int theId) {
			this.id = theId;
		}
	}

	// id must match EnemyMovement*
	enum EnemyTypeMovement {
		NONE(0), FLYING_ROTATING(1), FLYING_ANIMLOOP(2);

		final int id;

		private EnemyTypeMovement(int theId) {
			this.id = theId;
		}
	}

	private String bobtypeId;
	private List<Integer> boundingBox;
	private int hitpoints;
	private int score;
	private String bullettype;
	private int shootInitialDelay;
	private int shootDelay;
	private EnemyTypeLayer layer;
	private boolean collidesWithPlayer;
	private boolean collidesWithPlayerShot;
	private boolean destroyable;
	private EnemyTypeMovement movement;
	private int animloopDelay;

	private byte[] rawdata;

	EnemyTypeSource(TargetFile theParent) {
		super(theParent);
	}

	@Override
	public SourceType getType() {
		return SourceType.ENEMY_TYPE;
	}

	@SuppressWarnings("unchecked")
	@Override
	public void initFromConfig(LinkedHashMap<String, Object> parameter) {
		super.initFromConfig(parameter);
		//
		if (parameter.containsKey("bobtypeId")) {
			this.bobtypeId = (String) parameter.get("bobtypeId");
		} else {
			throw new IllegalArgumentException("bobtypeId not defined!");
		}
		//
		if (parameter.containsKey("boundingBox")) {
			this.boundingBox = (List<Integer>) parameter.get("boundingBox");
			if (this.boundingBox.size() != 4) {
				throw new IllegalArgumentException("boundingBox not defined correctly!");
			}
		} else {
			throw new IllegalArgumentException("boundingBox not defined!");
		}
		//
		if (parameter.containsKey("hitpoints")) {
			this.hitpoints = (int) parameter.get("hitpoints");
		} else {
			throw new IllegalArgumentException("hitpoints not defined!");
		}
		//
		if (parameter.containsKey("score")) {
			this.score = (int) parameter.get("score");
		} else {
			throw new IllegalArgumentException("score not defined!");
		}
		//
		if (parameter.containsKey("bullettype")) {
			this.bullettype = (String) parameter.get("bullettype");
		} else {
			this.bullettype = null; // optional parameter
		}
		//
		if (parameter.containsKey("shootInitialDelay")) {
			this.shootInitialDelay = (int) parameter.get("shootInitialDelay");
		} else {
			if (this.bullettype != null) {
				throw new IllegalArgumentException("shootInitialDelay not defined!");
			} else {
				this.shootInitialDelay = 0;
			}
		}
		//
		if (parameter.containsKey("shootDelay")) {
			this.shootDelay = (int) parameter.get("shootDelay");
		} else {
			if (this.bullettype != null) {
				throw new IllegalArgumentException("shootDelay not defined!");
			} else {
				this.shootDelay = 0;
			}
		}
		//
		if (parameter.containsKey("layer")) {
			this.layer = EnemyTypeLayer.valueOf((String) parameter.get("layer"));
		} else {
			throw new IllegalArgumentException("layer not defined!");
		}
		//
		if (parameter.containsKey("collidesWithPlayer")) {
			this.collidesWithPlayer = ((Boolean) parameter.get("collidesWithPlayer")).booleanValue();
		} else {
			throw new IllegalArgumentException("collidesWithPlayer not defined!");
		}
		//
		if (parameter.containsKey("collidesWithPlayerShot")) {
			this.collidesWithPlayerShot = ((Boolean) parameter.get("collidesWithPlayerShot")).booleanValue();
		} else {
			throw new IllegalArgumentException("collidesWithPlayerShot not defined!");
		}
		//
		if (parameter.containsKey("destroyable")) {
			this.destroyable = ((Boolean) parameter.get("destroyable")).booleanValue();
		} else {
			throw new IllegalArgumentException("destroyable not defined!");
		}
		//
		if (parameter.containsKey("movement")) {
			this.movement = EnemyTypeMovement.valueOf((String) parameter.get("movement"));
		} else {
			throw new IllegalArgumentException("movement not defined!");
		}
		//
		if (parameter.containsKey("animloopDelay")) {
			this.animloopDelay = (int) parameter.get("animloopDelay");
		} else {
			this.animloopDelay = -1; // optional parameter
		}
	}

	@Override
	public void readAndConvertSourceData(Config config) throws Exception {
		var optSource = this.getParent().getSource(this.bobtypeId);
		if (optSource.isEmpty()) {
			throw new IllegalArgumentException("bobtypeId not found!");
		}
		var outputStream = new ByteArrayOutputStream();
		//
		BINARY_VALUE_CONVERTER.writeLong(this.bobtypeId, outputStream); // enemytype_bobtype_id
		BINARY_VALUE_CONVERTER.writeLong(0, outputStream); // enemytype_bobtype_pointer
		this.boundingBox.stream().forEach(i -> {
			BINARY_VALUE_CONVERTER.writeWord(i, outputStream); // enemytype_bounding_box
		});
		BINARY_VALUE_CONVERTER.writeWord(this.hitpoints, outputStream); // enemytype_hitpoints
		BINARY_VALUE_CONVERTER.writeWordBCD(this.score, outputStream); // enemytype_score
		BINARY_VALUE_CONVERTER.writeLong(this.bullettype, outputStream); // enemytype_bullettype_id
		BINARY_VALUE_CONVERTER.writeLong(0, outputStream); // enemytype_bullettype_pointer
		BINARY_VALUE_CONVERTER.writeWord(this.shootInitialDelay, outputStream); // enemytype_shoot_initial_delay
		BINARY_VALUE_CONVERTER.writeWord(this.shootDelay, outputStream); // enemytype_shoot_delay
		BINARY_VALUE_CONVERTER.writeByte(this.layer.id, outputStream); // enemytype_layer
		BINARY_VALUE_CONVERTER.writeByte(this.collidesWithPlayer ? 1 : 0, outputStream); // enemytype_collides_with_player
		BINARY_VALUE_CONVERTER.writeByte(this.collidesWithPlayerShot ? 1 : 0, outputStream); // enemytype_collides_with_playershot
		BINARY_VALUE_CONVERTER.writeByte(this.destroyable ? 1 : 0, outputStream); // enemytype_destroyable
		BINARY_VALUE_CONVERTER.writeByte(this.movement.id, outputStream); // enemytype_movement
		if (this.movement == EnemyTypeMovement.FLYING_ANIMLOOP) {
			if (this.animloopDelay < 1) {
				throw new IllegalArgumentException("invalid value for animloopDelay!");

			}
			var bobType = (BobTypeSource) this.getParent().getSource(this.bobtypeId).get();
			var bobTypeGfx = (GfxSource) this.getParent().getSource(bobType.getGfxId()).get();
			var widthOfOneFrameInBytes = bobType.getWidth() / 8;
			var numberOfAnimFrames = bobTypeGfx.getWidth() / bobType.getWidth();
			BINARY_VALUE_CONVERTER.writeByte(this.animloopDelay, outputStream); // enemytype_animloop_delay
			BINARY_VALUE_CONVERTER.writeWord(widthOfOneFrameInBytes, outputStream); // enemytype_animloop_add
			BINARY_VALUE_CONVERTER.writeWord(widthOfOneFrameInBytes * numberOfAnimFrames, outputStream); // enemytype_animloop_end

		} else {
			BINARY_VALUE_CONVERTER.writeByte(0, outputStream); // enemytype_animloop_delay
			BINARY_VALUE_CONVERTER.writeWord(0, outputStream); // enemytype_animloop_add
			BINARY_VALUE_CONVERTER.writeWord(0, outputStream); // enemytype_animloop_end
		}
		//
		this.rawdata = outputStream.toByteArray(); // length = enemytype_sizeof
	}

	@Override
	public int length() {
		return this.rawdata.length;
	}

	@Override
	public void calcAdditionalData(Config config) throws Exception {
		// not needed
	}

	@Override
	public void writeRawData(Config config, OutputStream data) throws Exception {
		LOG.print(String.format("writing rawdata of \"%s%s\"", this.getId().toString(), this.getFilename()));
		data.write(this.rawdata);
	}

	@Override
	public List<IndexEntry> getIndex() {
		return Arrays.asList(IndexEntry.create(this.getId(), new byte[0], this)); // no metadata
	}
}
