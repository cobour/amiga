package de.spozzfroin.amiga.datatool.config.sources;

import java.io.OutputStream;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;

import de.spozzfroin.amiga.datatool.config.Config;
import de.spozzfroin.amiga.datatool.config.IndexEntry;
import de.spozzfroin.amiga.datatool.config.TargetFile;
import de.spozzfroin.amiga.datatool.util.BinaryValueConverter;

class EnemyBulletDefinitionListSource extends AbstractSource {

	private static final BinaryValueConverter BINARY_VALUE_CONVERTER = BinaryValueConverter.getInstance();

	private List<String> enemyBulletDefinitionList;

	public EnemyBulletDefinitionListSource(TargetFile theParent) {
		super(theParent);
	}

	@Override
	public SourceType getType() {
		return SourceType.ENEMY_BULLET_DEFINITION_LIST;
	}

	@SuppressWarnings("unchecked")
	@Override
	public void initFromConfig(LinkedHashMap<String, Object> parameter) {
		super.initFromConfig(parameter);
		//
		if (parameter.containsKey("enemyBulletDefinitionList")) {
			this.enemyBulletDefinitionList = (List<String>) parameter.get("enemyBulletDefinitionList");
		} else {
			throw new IllegalArgumentException("enemyBulletDefinitionList not defined!");
		}
	}

	@Override
	public void readAndConvertSourceData(Config config) throws Exception {
		// nothing to do here
	}

	@Override
	public int length() {
		return (this.enemyBulletDefinitionList.size() * 4) + 2;
	}

	@Override
	public void calcAdditionalData(Config config) throws Exception {
		// nothing to do here
	}

	@Override
	public void writeRawData(Config config, OutputStream outputStream) throws Exception {
		LOG.print(String.format("writing rawdata of \"%s%s\"", this.getId().toString(), this.getFilename()));
		// write to raw here because only refs to other sources are written
		BINARY_VALUE_CONVERTER.writeWord(this.enemyBulletDefinitionList.size(), outputStream);
		for (var oneDef : this.enemyBulletDefinitionList) {
			var optSource = this.getParent().getSource(oneDef);
			if (optSource.isEmpty()) {
				throw new IllegalArgumentException("enemyBulletDefinition not found: " + oneDef);
			}
			BINARY_VALUE_CONVERTER.writeLong(oneDef, outputStream);
		}
	}

	@Override
	public List<IndexEntry> getIndex() {
		return Arrays.asList(IndexEntry.create(this.getId(), new byte[0], this)); // no metadata
	}
}
