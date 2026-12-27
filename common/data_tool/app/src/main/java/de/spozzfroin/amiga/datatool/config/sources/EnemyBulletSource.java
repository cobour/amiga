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

public class EnemyBulletSource extends AbstractSource {

	private static final BinaryValueConverter BINARY_VALUE_CONVERTER = BinaryValueConverter.getInstance();

	private String enemytypeId;
	private List<String> directions;

	private byte[] rawdata;

	public EnemyBulletSource(TargetFile theParent) {
		super(theParent);
	}

	@Override
	public SourceType getType() {
		return SourceType.ENEMY_BULLET;
	}

	@SuppressWarnings("unchecked")
	@Override
	public void initFromConfig(LinkedHashMap<String, Object> parameter) {
		super.initFromConfig(parameter);
		//
		if (parameter.containsKey("enemytypeId")) {
			this.enemytypeId = (String) parameter.get("enemytypeId");
		} else {
			throw new IllegalArgumentException("enemytypeId not defined!");
		}
		//
		if (parameter.containsKey("directions")) {
			this.directions = (List<String>) parameter.get("directions");
			if (this.directions.size() != 16) {
				throw new IllegalArgumentException("directions incorrect count!");
			}
		} else {
			throw new IllegalArgumentException("directions not defined!");
		}
	}

	@Override
	public void readAndConvertSourceData(Config config) throws Exception {
		var outputStream = new ByteArrayOutputStream();
		BINARY_VALUE_CONVERTER.writeLong(this.enemytypeId, outputStream); // df_tld_enm_enemytype
		BINARY_VALUE_CONVERTER.writeLong(0, outputStream); // df_tld_enm_xpos
		BINARY_VALUE_CONVERTER.writeLong(0, outputStream); // df_tld_enm_ypos
		BINARY_VALUE_CONVERTER.writeLong(0, outputStream); // df_tld_enm_level_ypos
		BINARY_VALUE_CONVERTER.writeLong(0, outputStream); // df_tld_enm_movement
		this.directions.stream().forEach(d -> {
			BINARY_VALUE_CONVERTER.writeLong(d, outputStream); // enemybullet_directions
		});
		this.rawdata = outputStream.toByteArray(); // length = enemybullet_sizeof
	}

	@Override
	public int length() {
		return 84; // enemybullet_sizeof
	}

	@Override
	public void calcAdditionalData(Config config) throws Exception {
		// nothing to do here
	}

	@Override
	public void writeRawData(Config config, OutputStream outputStream) throws Exception {
		LOG.print(String.format("writing rawdata of \"%s%s\"", this.getId().toString(), this.getFilename()));
		outputStream.write(this.rawdata);
	}

	@Override
	public List<IndexEntry> getIndex() {
		return Arrays.asList(IndexEntry.create(this.getId(), new byte[0], this)); // no metadata
	}
}
